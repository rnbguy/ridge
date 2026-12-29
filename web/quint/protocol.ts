import { parse } from "./frontend"
type Model = { tla: string; cfg: string }
type Report = {
  title: string
  kind: string
  stats: string
  text: string
  states: string[]
}
type Done = {
  code: number | null
  files?: Record<string, Uint8Array>
  error?: string
}
export type Invoke = <T>(params: object) => T
export function encode(params: object) {
  return JSON.stringify(params, (_, v) =>
    typeof v === "bigint" ? v.toString() : v,
  )
}
export function compiler(call: Invoke) {
  function translate(source: string, inv: string, dead: boolean) {
    const analyzed = parse(source)
    return call<Model>({ mode: "compile", ...analyzed, inv, dead })
  }
  function report(
    { code, files, error }: Done,
    log: string,
    inv: string,
    dead: boolean,
  ) {
    const trace = files?.["trace.json"]
    return call<Report>({
      mode: "report",
      code,
      error,
      log,
      inv,
      dead,
      trace: trace ? new TextDecoder().decode(trace) : "",
    })
  }
  return { translate, report }
}
