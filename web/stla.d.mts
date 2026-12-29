export function start(options: {
  module: WebAssembly.Module
  processors: number
  heapMb: number
  files: Record<string, string>
  args: string[]
  out(fd: number, bytes: Uint8Array): void
}): {
  done: Promise<{
    code: number | null
    error?: string
    files?: Record<string, Uint8Array>
  }>
}
