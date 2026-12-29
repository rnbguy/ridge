# Rebuild from source

Start in a fresh checkout on x86-64 Ubuntu 24.04 with Git, curl and sudo. For a transfer without history, use `git archive --format=tar HEAD | zstd -8 > ridge.tar.zst`. This includes tracked sources, lockfiles, documentation and test evidence. Keep binaries, dependency caches and generated runs out of the transfer.

## Dependencies

For the complete reference suite, start with a clean Ubuntu 24.04 checkout. For CI and a standalone build, install clang-18, lld-18, Node 24 and Python pip, then run `distribution/bootstrap.sh` instead of this block. The browser runtime and native parser are pinned to sTLA+ 1.13.0.

```bash
set -euo pipefail
mkdir -p tools checker/lib runs/audit
cd tools
fetch() { curl --retry 3 -fsSL "$1" -o "$2"; echo "$3  $2" | sha256sum -c -; }

fetch https://github.com/anomalyco/blood/releases/download/v0.0.26/blood-0.0.26-linux-x86_64.tar.gz blood-0.0.26-linux-x86_64.tar.gz 48d8559540831112ae35d5699db990eec5176566eee8e3ac29505fd34e62c1e6
tar xf blood-0.0.26-linux-x86_64.tar.gz
fetch https://github.com/vjeux/stlaplus/releases/download/v1.13.0/stla-linux-x86_64.tar.gz stla-linux-x86_64.tar.gz 40dcb7d4868328000ee64f5499514ce30efc5b78f973e8304ffca2f02c7cf0f4
tar xf stla-linux-x86_64.tar.gz
fetch https://raw.githubusercontent.com/vjeux/stlaplus/30e09e7adc58f12a560ddb78469c11d97dc539ae/check/stla.wasm.gz ../web/stla.wasm.gz 69ea307927a2303350b3f10b8018cb6e595f286e29185e64a8ae6d10a4bacbce


fetch https://github.com/apalache-mc/apalache/releases/download/v0.63.0/apalache.tgz apalache.tgz 0d135c7a5756a0bb47174a6767ca05dbebbc6ad3e2254f0f19fa574ea86d4da8
tar xf apalache.tgz
fetch https://github.com/adoptium/temurin21-binaries/releases/download/jdk-21.0.13.1%2B2/OpenJDK21U-jre_x64_linux_hotspot_21.0.13.1_2.tar.gz java.tgz 18f44fab9065217f3ba61d0eef8a7b5f3c3713aa7293001b0d4ac10ede3850f0
mkdir -p jre; tar xf java.tgz --strip-components=1 -C jre
fetch https://github.com/tlaplus/tlaplus/releases/download/v1.8.0/tla2tools.jar tla2tools-1.8.0.jar 660e7b331afbf57249801377f8352d12d953c838bf94e1dedd6b4c42bc6766c8


git clone -q --depth 1 -b v0.63.0 https://github.com/apalache-mc/apalache reference
git clone -q --filter=blob:none --sparse --depth 1 -b v1.13.0 https://github.com/vjeux/stlaplus.git stla-src


sudo apt-get update -qq; sudo apt-get install -y -qq python3-pip time
mkdir -p cvc
(cd cvc && apt-get download cvc5 libcvc5-1 libcvc5parser1 libcln6 libcryptominisat5-5.11t64 && for deb in *.deb; do dpkg-deb -x "$deb" .; done)
apt-get download caddy clang-18 libclang-common-18-dev libclang-cpp18 libgcc-13-dev libllvm18 libstdc++-13-dev lld-18
for f in *.deb; do if [[ $f == caddy* ]]; then dpkg-deb -x "$f" static; else dpkg-deb -x "$f" llvm;fi; done
pip install -q --target z3py z3-solver==4.14.1.0; cp z3py/z3/lib/libz3.so ../checker/lib/
pip install -q --target browser nodejs-wheel==24.19.0 playwright==1.66.1
export PATH="$PWD/browser/bin:$PATH" PYTHONPATH=$PWD/browser
playwright install --with-deps --only-shell chromium
cd ..
source ./env.sh
# Populate an empty package cache first. Reject any lockfile drift.
lock=$(sha256sum package.lock)
blood pkg fetch
echo "$lock" | sha256sum --check
blood pkg fetch --frozen
cp -r tools/reference/test/tla runs/audit/
cp -r tools/reference/docs/src runs/audit/docs
cp tools/reference/src/tla/*.tla runs/audit/tla/
cp runs/audit/tla/{Apalache,Variants}.tla runs/audit/tla/bin-search/
```

## Build and serve

For the single-file build and test commands see [distribution](distribution/README.md). The following commands build the separate development binaries.

```bash
(cd checker && blood check && blood test ridge --engine vm --frozen && blood build --frozen --release --opt 3 --lto full -o ../ridge)
(cd parity && blood check && blood test parity --engine vm --frozen && blood build --frozen --release --opt 3 --lto full -o ../runs/parity)
(cd quint && blood check && blood test qcheck qtla qtrace qir qwasm --engine vm --frozen)
(cd web && npm ci && npm run build:wasm && npm run build)
tools/static/usr/bin/caddy run --config web/Caddyfile
```

From another terminal, source env.sh and run `(cd web && npm test)`. See [differential checks](PORTING.md) to compare the optimized binary with Apalache, TLC and sTLA+.
