#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
source ./env.sh
echo '5bced4401cd76d5acab201353ae29ae4462d8e6fd752511cbc0a7a3c30517c45  tools/stla/stla' | sha256sum -c -
mkdir -p runs
tmp=$(mktemp -d "$ROOT/runs/bundle.XXXXXXXX")
trap 'rm -rf -- "$tmp"' EXIT
p="$tmp/payload"
mkdir -p "$p"/{bin,lib,licenses/stla,licenses/blood} "$tmp/launcher"
blood pkg fetch --frozen
(cd checker && blood build --frozen --release --opt 3 --lto full -o "$p/bin/ridge-core")
(cd rpc && blood build --frozen --release --opt 3 --lto full -o "$p/bin/ridge-rpc")
cp tools/stla/stla tools/cvc/usr/bin/cvc5 "$p/bin/"
cp -a tools/cvc/usr/lib/x86_64-linux-gnu/*.so* "$p/lib/"
cp -L tools/z3py/z3/lib/libz3.so.4.14 "$p/lib/"
cp -r modules "$p/"
cp -r tools/stla/{LICENSE,licenses} "$p/licenses/stla/"
cp tools/{LICENSE,*NOTICES*,UNICODE-LICENSE*} "$p/licenses/blood/"
cp distribution/Z3-LICENSE "$p/licenses/"
cp -r tools/cvc/usr/share/doc "$p/licenses/cvc5"
tar --sort=name --mtime=@0 --owner=0 --group=0 -C "$p" -cf - bin lib modules licenses | gzip -n >"$tmp/data.gz"
size=$(stat -c%s "$tmp/data.gz")
id=$(sha256sum "$tmp/data.gz" | cut -d' ' -f1)
cp distribution/{main.blood,cli.blood,package.blood} "$tmp/launcher/"
printf 'namespace bundle\nfn archiveSize()->str {"%s"}\nfn archiveId()->str {"%s"}\n' "$size" "$id" >"$tmp/launcher/payload.blood"
(cd "$tmp/launcher" && blood pkg lock --offline && blood build --frozen --release --opt 3 --lto full -o "$tmp/stub")
cat "$tmp/stub" "$tmp/data.gz" >"$tmp/ridge"
chmod 755 "$tmp/ridge"
mv "$tmp/ridge" runs/ridge
sha256sum runs/ridge
