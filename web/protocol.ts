export type Language = "quint" | "tla"
export type Backend = "ridge" | "stla"
export interface CheckRequest {
  language: Language
  backend: Backend
  source: string
  mode: "inv" | "temporal"
  property: string
  bound: number
  preview: boolean
}
export type ResponseData =
  | { kind: "progress"; message: string }
  | { kind: "generated"; source: string }
  | {
      kind: "result"
      text: string
      status: "ok" | "bad" | "issue"
      states?: unknown[]
      summary?: string
    }
