export ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
export PATH="$ROOT:$ROOT/tools:$ROOT/tools/stla:$ROOT/tools/llvm/usr/bin:$PATH"
export LD_LIBRARY_PATH="$ROOT/tools/z3py/z3/lib:$ROOT/tools/llvm/usr/lib/x86_64-linux-gnu:${LD_LIBRARY_PATH:-}"
if [[ -x "$ROOT/tools/llvm/usr/bin/clang-18" ]]; then export BLOOD_CC="$ROOT/tools/llvm/usr/bin/clang-18"; fi
export RIDGE_MODULES="$ROOT/modules"
export PATH="$ROOT/tools/jre/bin:$ROOT/tools/browser/bin:$PATH"
export PYTHONPATH="$ROOT/tools/browser${PYTHONPATH:+:$PYTHONPATH}"
export PATH="$ROOT/tools/cvc/usr/bin:$PATH" LD_LIBRARY_PATH="$ROOT/tools/cvc/usr/lib/x86_64-linux-gnu:$LD_LIBRARY_PATH"
