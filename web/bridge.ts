declare const nativeModules: string[]
type Z3Function = (...args: number[]) => number
type Solver = Record<`_Z3_${string}`, Z3Function> & {
  _malloc(size: number): number
  _free(ptr: number): void
  HEAPU8: Uint8Array
}
declare function initZ3(options: {
  locateFile(file: string): string
}): Promise<Solver>
type Checker = WebAssembly.Exports & {
  memory: WebAssembly.Memory
  __wasm_call_ctors(): void
  blood_alloc(length: number, alignment: number): number
  verify(input: number, size: number, output: number, capacity: number): number
}
// Host-only adapters for workers, Emscripten memory and the five Z3 C imports.
type RequestData = import("./protocol").CheckRequest
type Reply = import("./protocol").ResponseData
type QuintCompiler = typeof import("./quint/compiler.js")
function send(m: Reply) {
  postMessage(m)
}
const text = new TextDecoder(),
  utf8 = new TextEncoder(),
  max = 4 << 20
async function compile(source: string, property: string) {
  const compiler: QuintCompiler = await import(
    new URL("./quint.js", location.href).href
  )
  return compiler.translate(source, property, false)
}
function decodeNames(value: unknown): unknown {
  if (Array.isArray(value)) return value.map(decodeNames)
  if (!value || typeof value !== "object") return value
  return Object.fromEntries(
    Object.entries(value).map(([k, v]) => [
      k.replace(/^q_/, ""),
      decodeNames(v),
    ]),
  )
}
async function check(request: RequestData) {
  const { mode, backend, bound, property } = request
  if (!/^[a-zA-Z_]\w*$/.test(property))
    throw Error("Enter a single property name.")
  const quint = request.language === "quint"
  let source = request.source
  if (quint) {
    send({ kind: "progress", message: "Compiling Quint…" })
    const model = await compile(source, property)
    if (
      !request.preview &&
      (mode === "temporal") !== model.cfg.includes("\nPROPERTY ")
    )
      throw Error(
        "Choose the matching property type for this Quint definition.",
      )
    source = model.tla
    send({ kind: "generated", source })
    if (request.preview) return
  }
  const name = source.match(/^\s*-{4,}\s*MODULE\s+([a-zA-Z_]\w*)\s*-{4,}/m)?.[1]
  if (!name)
    throw Error(
      "Expected a TLA+ module header, for example ---- MODULE Counter ----",
    )
  const file = name + ".tla",
    init = quint ? "q_init" : "Init",
    next = quint ? "q_step" : "Next",
    inv = quint ? "q_" + property : property
  send({
    kind: "progress",
    message:
      backend === "ridge" ? "Checking with Ridge…" : "Exploring with sTLA+…",
  })
  const [{ start }, module] = await Promise.all([
    import(new URL("../stla.mjs", location.href).href) as Promise<
      typeof import("./stla.mjs")
    >,
    fetch("../stla.wasm.gz").then((r) =>
      WebAssembly.compileStreaming(
        new Response(r.body!.pipeThrough(new DecompressionStream("gzip")), {
          headers: { "Content-Type": "application/wasm" },
        }),
      ),
    ),
  ])
  const files: Record<string, string> = {}
  if (!quint)
    await Promise.all(
      [
        ...nativeModules.filter(
          (name) =>
            backend === "ridge" || !["Sequences", "Bags"].includes(name),
        ),
        "TwoPhaseTyped",
        "TwoPhaseTyped_typedefs",
      ].map(async (k) => {
        const asset = k === "Folds" && backend === "ridge" ? "RidgeFolds" : k
        const r = await fetch("../specs/" + asset + ".tla")
        if (!r.ok) throw Error("Missing support module " + k)
        files[k + ".tla"] = await r.text()
      }),
    )
  files[file] = source
  if (backend === "stla") {
    files[name + ".cfg"] =
      "INIT " +
      init +
      "\nNEXT " +
      next +
      "\n" +
      (mode === "inv" ? "INVARIANT " : "PROPERTY ") +
      inv +
      "\nCHECK_DEADLOCK FALSE\n"
    let log = ""
    const done = await start({
      module,
      processors: 1,
      heapMb: 320,
      files,
      args: ["tlc", "-workers", "1", "-dumpTrace", "json", "trace.json", name],
      out: (_, b) => {
        log = (log + text.decode(b, { stream: true })).slice(-160000)
      },
    }).done
    log += text.decode()
    const stats = log.match(
      /([\d,]+) states generated, ([\d,]+) distinct states found/,
    )
    const summary = stats
      ? stats[2] + " distinct states · " + stats[1] + " generated"
      : ""
    if (done.code === 0 && log.includes("No error has been found")) {
      send({
        kind: "result",
        text: "Exploration complete. No violation found.\n" + summary,
        status: "ok",
      })
      return
    }
    if (done.code === 12 || done.code === 13) {
      const raw = done.files?.["trace.json"]
      let states: unknown[] = []
      if (raw) {
        try {
          const obj = JSON.parse(text.decode(raw)) as {
            counterexample?: { state?: [number, unknown][] }
          }
          states =
            obj.counterexample?.state?.map((pair) =>
              quint ? decodeNames(pair[1]) : pair[1],
            ) ?? []
        } catch {}
      }
      // TLC numbers states from 1 and stores the closing edge separately.
      const back = log.match(/Back to state (\d+)/i)
      if (
        mode === "temporal" &&
        back &&
        Number(back[1]) >= 1 &&
        Number(back[1]) <= states.length
      )
        states.push(states[Number(back[1]) - 1])
      send({
        kind: "result",
        status: "bad",
        text: log,
        states,
        summary: mode === "temporal" ? "Temporal violation" : summary,
      })
      return
    }
    throw Error(done.error || log || "sTLA+ exited without a completed check")
  }
  const args = [
    "check",
    "--init=" + init,
    "--next=" + next,
    "--" + mode + "=" + inv,
    "--length=" + bound,
    file,
  ]
  const output = await symbolic(module, start, files, file, source, args)
  if (output.startsWith("{")) {
    const trace = JSON.parse(output) as {
      states: unknown[]
      "#meta"?: { description?: string }
    }
    if (!Array.isArray(trace.states) || trace.states.length === 0)
      throw Error("The checker returned an empty trace.")
    send({
      kind: "result",
      status: "bad",
      states: quint ? trace.states.map(decodeNames) : trace.states,
      text: output,
      summary:
        trace["#meta"]?.description === "Deadlock"
          ? "Deadlock"
          : mode === "temporal"
            ? "Temporal violation"
            : undefined,
    })
  } else
    send({
      kind: "result",
      status: output.startsWith("No violation through") ? "ok" : "issue",
      text: output,
    })
}
onmessage = ({ data }: MessageEvent<RequestData>) =>
  void check(data).catch((e: unknown) =>
    send({
      kind: "result",
      status: "issue",
      text: e instanceof Error ? e.message : String(e),
    }),
  )

async function symbolic(
  module: WebAssembly.Module,
  start: typeof import("./stla.mjs").start,
  files: Record<string, string>,
  file: string,
  source: string,
  args: string[],
) {
  importScripts("../z3-built.js")
  const [z, checker] = await Promise.all([
    initZ3({ locateFile: (file) => new URL("../" + file, location.href).href }),
    WebAssembly.compileStreaming(fetch("../ridge.wasm")),
  ])
  let xml = "",
    err = ""
  const status = await start({
    module,
    processors: 1,
    heapMb: 192,
    files,
    args: ["xml", "-o", file],
    out: (fd, b) => {
      if (fd === 1) xml += text.decode(b)
      else err += text.decode(b)
    },
  }).done
  if (status.code !== 0) throw Error(err || status.error || xml)
  let host: Checker, buf: number
  const env: Record<string, WebAssembly.ImportValue> = {}
  for (const op of [
    "Z3_mk_config",
    "Z3_mk_context",
    "Z3_del_config",
    "Z3_del_context",
  ] as const) {
    env[op] = (...xs: bigint[]) => BigInt(z[`_${op}`](...xs.map(Number)) || 0)
  }
  env.Z3_eval_smtlib2_string = (ctx: bigint, src: number) => {
    const bytes = new Uint8Array(host.memory.buffer),
      end = bytes.indexOf(0, src)
    if (end < 0) throw Error("Unterminated SMT query")
    const ptr = z._malloc(end - src + 1)
    try {
      z.HEAPU8.set(bytes.subarray(src, end + 1), ptr)
      const result = z._Z3_eval_smtlib2_string(Number(ctx), ptr)
      const response = z.HEAPU8.subarray(
        result,
        z.HEAPU8.indexOf(0, result) + 1,
      )
      if (response.length >= max) throw Error("Z3 response too large")
      bytes.set(response, buf)
      return buf
    } finally {
      z._free(ptr)
    }
  }
  host = (await WebAssembly.instantiate(checker, { env })).exports as Checker
  host.__wasm_call_ctors()
  const input = utf8.encode(
    JSON.stringify({
      xml,
      source,
      extra: files["TwoPhaseTyped_typedefs.tla"] ?? "",
      args,
    }),
  )
  const alloc = (n: number) => host.blood_alloc(n, 16) >>> 0
  const ip = alloc(input.length),
    op = alloc(max)
  buf = alloc(max)
  new Uint8Array(host.memory.buffer).set(input, ip)
  const n = host.verify(ip, input.length, op, max)
  if (!n) throw Error("WASM trap or output too large")
  return text.decode(new Uint8Array(host.memory.buffer, op, n))
}
