#!/usr/bin/env bash
# Native runners only. The ARM distributions use upstream static cvc5.
set -euo pipefail
cd "$(dirname "$0")/.."
case "$(uname -s)-$(uname -m)" in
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
mkdir -p tools checker/lib runs
cd tools
fetch() {
  curl -fsSL --retry 4 "$1" -o "$2"
  echo "$3  $2" | shasum -a 256 -c -
}
fetch "https://github.com/anomalyco/blood/releases/download/v0.0.26/blood-0.0.26-$platform.tar.gz" blood.tar.gz "$blood_hash"
tar xf blood.tar.gz
fetch "https://github.com/vjeux/stlaplus/releases/download/v1.13.0/stla-$platform.tar.gz" stla.tar.gz "$stla_hash"
tar xf stla.tar.gz
os=Linux
if [[ $platform == macos-arm64 ]]; then os=macOS; fi
fetch "https://github.com/cvc5/cvc5/releases/download/cvc5-1.5.0/cvc5-$os-arm64-static.zip" cvc5.zip "$cvc_hash"
unzip -qo cvc5.zip
mv "cvc5-$os-arm64-static" cvc-static
python3 -m pip install --only-binary=:all: --target z3py --no-deps z3-solver==4.14.1.0
cp "z3py/z3/lib/$z3" ../checker/lib/
cd ..
source ./env.sh
blood pkg fetch
git diff --exit-code package.lock
blood pkg fetch --frozen
