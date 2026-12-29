import isEqual = require("lodash/isEqual")
function assert(ok: unknown, msg?: string): asserts ok {
  if (!ok) throw new Error(msg || "Assertion failed")
}
assert.fail = (msg: string): never => {
  throw new Error(msg)
}
assert.ok = assert
assert.strict = assert
assert.isDeepStrictEqual = isEqual
assert.inspect = { custom: Symbol.for("nodejs.util.inspect.custom") }
export = assert
