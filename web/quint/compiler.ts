import { compiler, encode } from "./protocol"
interface Runtime {
  memory: WebAssembly.Memory
  blood_alloc(n: number, align: number): number
  blood_free(ptr: number, n: number): void
  __wasm_call_ctors(): void
  process_json(input: number, n: number, output: number, size: number): bigint
}
const url = new URL("./quint.wasm", import.meta.url)
const binary = await (await fetch(url)).arrayBuffer()
const { instance } = await WebAssembly.instantiate(binary, {})
const wasm = instance.exports as unknown as Runtime
wasm.__wasm_call_ctors()
const enc = new TextEncoder(),
  dec = new TextDecoder()
function call<T>(params: object): T {
  const data = enc.encode(encode(params))
  const n = data.length
  const input = wasm.blood_alloc(n, 16) >>> 0
  if (!input) throw Error("Insufficient memory for verification input")
  try {
    new Uint8Array(wasm.memory.buffer, input, n).set(data)
    let size = Math.max(1024, 2 * n)
    for (;;) {
      const out = wasm.blood_alloc(size, 16) >>> 0
      if (!out) throw Error("Insufficient memory for verification output")
      let length: number
      try {
        length = Number(wasm.process_json(input, n, out, size))
        if (length <= size) {
          const result = JSON.parse(
            dec.decode(new Uint8Array(wasm.memory.buffer, out, length)),
          )
          if (result.error) throw Error(result.error)
          return result
        }
      } finally {
        wasm.blood_free(out, size)
      }
      size = length
    }
  } finally {
    wasm.blood_free(input, n)
  }
}
export const { translate, report } = compiler(call)
