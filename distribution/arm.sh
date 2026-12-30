#!/usr/bin/env bash
# Provision a native ARM runner or stage only the target files for Linux.
set -euo pipefail
cd "$(dirname "$0")/.."
host="$(uname -s)-$(uname -m)"
target=tools
cross=false
if [[ $# != 0 ]]; then
  [[ $# == 2 && $1 == --macos-deps && $2 == /* && $host == Linux-x86_64 ]] || exit 2
  target=$2
  host=Darwin-arm64
  cross=true
fi
case "$host" in
  Linux-aarch64)
    platform=linux-arm64
    blood_hash=5dfb7513c951b806aa32caf6c2bfedefd07e509571634624f5f27062ad219870
    stla_hash=d32de787f67b00df141b5a75aadd8380c64995c86933ace6ed2333e844198f97
    cvc_hash=c45433d352b5ca1af8ccbccd222cc2e2fa4e7b0d83a7a86372e02e2d49883f7e
    z3=libz3.so ;;
  Darwin-arm64)
    platform=macos-arm64
    blood_hash=d057a989731a975d68da322a5cee546b72dff5a0553ae9a7df0bf3cdbe2bf028
    stla_hash=ba2e8603318ba2bcebac779106f26e04fdad4ee5c5385ecb3f2c08d98f7ae4ab
    cvc_hash=6958a0816f2dffda05ba1fa576e4614fceeaf58651132c5e5100860f304694de
    z3=libz3.dylib ;;
  *) exit 2 ;;
esac
mkdir -p "$target" checker/lib runs
cd "$target"
fetch() {
  curl -fsSL --retry 4 "$1" -o "$2"
  echo "$3  $2" | shasum -a 256 -c -
}
if ! $cross; then
  fetch "https://github.com/anomalyco/blood/releases/download/v0.0.26/blood-0.0.26-$platform.tar.gz" blood.tar.gz "$blood_hash"
  tar xf blood.tar.gz
fi
fetch "https://github.com/vjeux/stlaplus/releases/download/v1.13.0/stla-$platform.tar.gz" stla.tar.gz "$stla_hash"
tar xf stla.tar.gz
os=Linux
if [[ $platform == macos-arm64 ]]; then os=macOS; fi
fetch "https://github.com/cvc5/cvc5/releases/download/cvc5-1.5.0/cvc5-$os-arm64-static.zip" cvc5.zip "$cvc_hash"
unzip -qo cvc5.zip
mv "cvc5-$os-arm64-static" cvc-static
if $cross; then
  # Only the link-time copy needs the loader-relative install name.
  mkdir link
  fetch https://raw.githubusercontent.com/ziglang/zig/0.14.1/lib/libc/darwin/libSystem.tbd link/libSystem.tbd cdb2217019505764ef1c0ede11f4702e5cbc8900aae7759bd08aed08ba5e6b33
  fetch https://files.pythonhosted.org/packages/f9/c9/a9f8de6dda37873ae8098a817c2f07d15989efff799b0e393a37862868b9/z3_solver-4.14.1.0-py3-none-macosx_13_0_arm64.whl z3.whl cb58bc05a88889d5ba6246ebc9f0d2f6cf346002fe73df4a4d8b358ac012ab44
  unzip -qj z3.whl '*/libz3.dylib'
  cp libz3.dylib link/
  llvm-install-name-tool-18 -id '@loader_path/../lib/libz3.dylib' link/libz3.dylib
  exit 0
fi
python3 -m pip install --only-binary=:all: --target z3py --no-deps z3-solver==4.14.1.0
cp "z3py/z3/lib/$z3" ../checker/lib/
cd ..
source ./env.sh
blood pkg fetch
git diff --exit-code package.lock
blood pkg fetch --frozen
