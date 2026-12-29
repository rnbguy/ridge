#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
source ./env.sh
if [[ $(uname -m) == x86_64 ]]; then echo '5bced4401cd76d5acab201353ae29ae4462d8e6fd752511cbc0a7a3c30517c45  tools/stla/stla' | sha256sum -c -; fi
mkdir -p runs
tmp=$(mktemp -d "$ROOT/runs/bundle.XXXXXXXX")
trap 'rm -rf -- "$tmp"' EXIT
p="$tmp/payload"
mkdir -p "$p"/{bin,lib,licenses/stla,licenses/blood} "$tmp/launcher"
blood pkg fetch --frozen
(cd checker && blood build --frozen --release --opt 3 --lto full -o "$p/bin/ridge-core")
(cd rpc && blood build --frozen --release --opt 3 --lto full -o "$p/bin/ridge-rpc")
cp -r modules "$p/"
cp -r tools/stla/{LICENSE,licenses} "$p/licenses/stla/"
cp tools/{LICENSE,*NOTICES*,UNICODE-LICENSE*} "$p/licenses/blood/"
cp distribution/Z3-LICENSE "$p/licenses/"
cp tools/stla/stla "$p/bin/"
cp LICENSE NOTICE.md "$p/licenses/"
if [[ $(uname -m) == x86_64 ]]; then
  cp tools/cvc/usr/bin/cvc5 "$p/bin/"
  cp -a tools/cvc/usr/lib/x86_64-linux-gnu/*.so* "$p/lib/"
  cp -r tools/cvc/usr/share/doc "$p/licenses/cvc5"
else
  cp tools/cvc-static/bin/cvc5 "$p/bin/"
  mkdir -p "$p/licenses/cvc5"
  cp -r tools/cvc-static/{COPYING,licenses} "$p/licenses/cvc5/"
fi
if [[ $(uname -s) == Darwin ]]; then
  cp checker/lib/libz3.dylib "$p/lib/"
  core="$p/bin/ridge-core"
  old=$(otool -L "$core" | awk '/libz3/{print $1;exit}')
  test -n "$old"
  install_name_tool -change "$old" '@loader_path/../lib/libz3.dylib' "$core"
  codesign --force --sign - "$core"
  COPYFILE_DISABLE=1 tar -C "$p" -cf - bin lib modules licenses | gzip -n >"$tmp/data.gz"
else
  cp -L tools/z3py/z3/lib/libz3.so.4.14 "$p/lib/"
  tar --sort=name --mtime=@0 --owner=0 --group=0 -C "$p" -cf - bin lib modules licenses | gzip -n >"$tmp/data.gz"
fi
size=$(wc -c <"$tmp/data.gz" | tr -d ' ')
id=$(shasum -a 256 "$tmp/data.gz" | cut -d' ' -f1)
printf 'RIDGE1:%s:' "$id" >"$tmp/section"
cat "$tmp/data.gz" >>"$tmp/section"
cp distribution/{main.blood,cli.blood,package.blood} "$tmp/launcher/"
printf 'namespace bundle\nfn archiveSize()->u64 {%s}\nfn archiveId()->str {"%s"}\n' "$size" "$id" >"$tmp/launcher/payload.blood"
if [[ $(uname -s) == Darwin ]]; then
  # Add the payload before the Apple linker creates its ad hoc signature.
  export RIDGE_SECTION="$tmp/section"
  export BLOOD_CC="$ROOT/distribution/ridge-clang"
fi
(cd "$tmp/launcher" && blood pkg lock --offline && blood build --frozen --release --opt 3 --lto full -o "$tmp/stub")
if [[ $(uname -s) == Darwin ]]; then
  codesign --verify --strict "$tmp/stub"
  mv "$tmp/stub" runs/ridge
else
  cat "$tmp/stub" "$tmp/section" >"$tmp/ridge"
  chmod 755 "$tmp/ridge"
  mv "$tmp/ridge" runs/ridge
fi
