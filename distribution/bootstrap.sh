#!/usr/bin/env bash
# Ubuntu 24.04 x86-64. Keep downloaded toolchains out of the source tree.
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p tools checker/lib runs
cd tools
fetch() {
  if ! echo "$3  $2" | sha256sum --check --status 2>/dev/null; then
    curl -fsSL --retry 4 "$1" -o "$2"
  fi
  echo "$3  $2" | sha256sum --check
}
fetch https://github.com/anomalyco/blood/releases/download/v0.0.26/blood-0.0.26-linux-x86_64.tar.gz blood-0.0.26-linux-x86_64.tar.gz 48d8559540831112ae35d5699db990eec5176566eee8e3ac29505fd34e62c1e6
tar xf blood-0.0.26-linux-x86_64.tar.gz
if [[ ${1:-} == --oracles ]]; then
  fetch https://github.com/tlaplus/tlaplus/releases/download/v1.8.0/tla2tools.jar tla2tools-1.8.0.jar 660e7b331afbf57249801377f8352d12d953c838bf94e1dedd6b4c42bc6766c8
  fetch https://github.com/apalache-mc/apalache/releases/download/v0.63.0/apalache.tgz apalache.tgz 0d135c7a5756a0bb47174a6767ca05dbebbc6ad3e2254f0f19fa574ea86d4da8
  tar xf apalache.tgz
  if [[ ! -x jre/bin/java ]]; then ln -s "$JAVA_HOME_21_X64" jre; fi
  if [[ ! -d reference ]]; then git clone -q --depth 1 -b v0.63.0 https://github.com/apalache-mc/apalache reference; fi
  test "$(git -C reference rev-parse HEAD)" = 67b8ec69d8b3d702ed9afcf6a4a086fe0ab3cb5f
  mkdir -p ../runs/audit/{docs,tla}
  cp -r reference/test/tla/. ../runs/audit/tla/
  cp -r reference/docs/src/. ../runs/audit/docs/
  cp reference/src/tla/*.tla ../runs/audit/tla/
  cp reference/src/tla/{Apalache,Variants}.tla ../runs/audit/tla/bin-search/
  exit 0
fi
if [[ ${1:-} == --blood-only ]]; then
  cd ..
  source ./env.sh
  blood pkg fetch
  git diff --exit-code package.lock
  blood pkg fetch --frozen
  exit 0
fi
fetch https://github.com/vjeux/stlaplus/releases/download/v1.13.0/stla-linux-x86_64.tar.gz stla-linux-x86_64.tar.gz 40dcb7d4868328000ee64f5499514ce30efc5b78f973e8304ffca2f02c7cf0f4
tar xf stla-linux-x86_64.tar.gz
fetch https://raw.githubusercontent.com/vjeux/stlaplus/30e09e7adc58f12a560ddb78469c11d97dc539ae/check/stla.wasm.gz ../web/stla.wasm.gz 69ea307927a2303350b3f10b8018cb6e595f286e29185e64a8ae6d10a4bacbce
mkdir -p cvc
(
  cd cvc
  apt-get download cvc5 libcvc5-1 libcvc5parser1 libcln6 libcryptominisat5-5.11t64
  for deb in *.deb; do dpkg-deb -x "$deb" .; done
)
python3 -m pip install --target z3py --no-deps z3-solver==4.14.1.0
cp z3py/z3/lib/libz3.so ../checker/lib/
cd ..
source ./env.sh
# Populate an empty package cache first. Reject any lockfile drift.
lock=$(sha256sum package.lock)
blood pkg fetch
echo "$lock" | sha256sum --check
blood pkg fetch --frozen
