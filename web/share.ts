// v2 uses standard Brotli. Accept previously shared v1 DEFLATE links.
// Limit decoded bytes as well as input length before parsing untrusted links.
const limit = 2 ** 21
const maxURL = 512 * 1024
export interface Snapshot {
  language: string
  backend: string
  example: string
  mode: string
  property: string
  bound: string
  source: string
}
export async function makeLink(s: Snapshot): Promise<string> {
  const blob = new Blob([
    JSON.stringify([
      s.language,
      s.backend,
      s.example,
      s.mode,
      s.property,
      s.bound,
      s.source,
    ]),
  ])
  if (blob.size > limit)
    throw Error(
      "Source exceeds the 2 MiB sharing limit. Download the file instead.",
    )
  const brotli = await (await import("brotli-wasm")).default
  const bytes = brotli.compress(new Uint8Array(await blob.arrayBuffer()))
  let binary = ""
  for (let i = 0; i < bytes.length; i += 8192)
    binary += String.fromCharCode(...bytes.subarray(i, i + 8192))
  const url = new URL(location.pathname, location.origin)
  url.hash =
    "r=2." +
    btoa(binary).replaceAll("+", "-").replaceAll("/", "_").replace(/=+$/, "")
  if (url.href.length > maxURL)
    throw Error("Compressed link exceeds 512 KiB. Download the file instead.")
  return url.href
}
export async function decodeLink(hash: string): Promise<Snapshot> {
  if (hash.length > maxURL || !/^#r=[12]\.[A-Za-z0-9_-]+$/.test(hash))
    throw Error("Invalid link")
  const data = atob(hash.slice(5).replaceAll("-", "+").replaceAll("_", "/"))
  const bytes = Uint8Array.from(data, (c) => c.charCodeAt(0))
  const decoded = hash.startsWith("#r=2.")
    ? await fromBrotli(bytes)
    : await fromDeflate(bytes)
  const tuple: unknown = JSON.parse(
    new TextDecoder("utf-8", { fatal: true }).decode(decoded),
  )
  if (
    !Array.isArray(tuple) ||
    tuple.length !== 7 ||
    tuple.some((v) => typeof v !== "string")
  )
    throw Error("Invalid snapshot")
  const [language, backend, example, mode, property, bound, source] =
    tuple as string[]
  if (
    !["tla", "quint"].includes(language) ||
    !["ridge", "stla"].includes(backend) ||
    !["inv", "temporal"].includes(mode) ||
    !/^([0-9]|[1-4][0-9]|50)$/.test(bound) ||
    /[\r\n]/.test(property)
  )
    throw Error("Invalid settings")
  return { language, backend, example, mode, property, bound, source }
}

async function fromBrotli(input: Uint8Array) {
  const codec = await (await import("brotli-wasm")).default
  const stream = new codec.DecompressStream()
  const output = new Uint8Array(limit + 1)
  let offset = 0,
    size = 0
  try {
    for (;;) {
      const result = stream.decompress(
        input.subarray(offset),
        Math.min(65536, output.length - size),
      )
      try {
        const chunk = result.buf
        if (size + chunk.length > limit) throw Error("Oversized link")
        output.set(chunk, size)
        size += chunk.length
        offset += result.input_offset
        if (
          result.code === codec.BrotliStreamResultCode.ResultSuccess &&
          offset === input.length
        )
          return output.subarray(0, size)
        if (
          result.code !== codec.BrotliStreamResultCode.NeedsMoreOutput ||
          !chunk.length
        )
          throw Error("Invalid link")
      } finally {
        result.free()
      }
    }
  } finally {
    stream.free()
  }
}
async function fromDeflate(input: Uint8Array<ArrayBuffer>) {
  const reader = new Blob([input])
    .stream()
    .pipeThrough(new DecompressionStream("deflate"))
    .getReader()
  const output = new Uint8Array(limit)
  let size = 0
  for (;;) {
    const chunk = await reader.read()
    if (chunk.done) return output.subarray(0, size)
    if (size + chunk.value.length > limit) {
      await reader.cancel()
      throw Error("Oversized link")
    }
    output.set(chunk.value, size)
    size += chunk.value.length
  }
}
