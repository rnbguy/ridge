#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
source ./env.sh
source distribution/stla.sh
unset RIDGE_DARWIN_LINK RIDGE_SECTION
mkdir -p runs
tmp=$(mktemp -d "$ROOT/runs/bundle.XXXXXXXX")
trap 'rm -rf -- "$tmp"' EXIT
deps="$ROOT/tools"
target=()
if [[ $# != 0 ]]; then
  [[ $# == 1 && $1 == --macos-arm64 ]] || exit 2
  deps="$tmp/darwin"
  distribution/arm.sh --macos-deps "$deps"
  export BLOOD_CC="$ROOT/distribution/darwin-clang" RIDGE_DARWIN_LINK="$deps/link"
  target=(--target aarch64-apple-darwin)
  stla_platform macos-arm64
else
  case "$(uname -s)-$(uname -m)" in
    Linux-x86_64) stla_platform linux-x86_64 ;;
    Linux-aarch64) stla_platform linux-arm64 ;;
    Darwin-arm64) stla_platform macos-arm64 ;;
    *) exit 2 ;;
  esac
fi
echo "$stla_binary  $deps/stla/stla" | shasum -a 256 -c -
p="$tmp/payload"
mkdir -p "$p"/{bin,lib,licenses/stla,licenses/blood} "$tmp/launcher"
blood pkg fetch --frozen
(cd checker && blood build "${target[@]}" --frozen --release --opt 3 --lto full -o "$p/bin/ridge-core")
(cd rpc && blood build "${target[@]}" --frozen --release --opt 3 --lto full -o "$p/bin/ridge-rpc")
shasum -a 256 -c modules/SHA256SUMS
cp -r modules "$p/"
cp -r "$deps"/stla/{LICENSE,licenses} "$p/licenses/stla/"
cp tools/{LICENSE,*NOTICES*,UNICODE-LICENSE*} "$p/licenses/blood/"
cp distribution/Z3-LICENSE "$p/licenses/"
cp "$deps"/stla/stla "$p/bin/"
cp LICENSE NOTICE.md "$p/licenses/"
if [[ -z ${RIDGE_DARWIN_LINK:-} && $(uname -m) == x86_64 ]]; then
  cp tools/cvc/usr/bin/cvc5 "$p/bin/"
  cp -a tools/cvc/usr/lib/x86_64-linux-gnu/*.so* "$p/lib/"
  cp -r tools/cvc/usr/share/doc "$p/licenses/cvc5"
else
  cp "$deps"/cvc-static/bin/cvc5 "$p/bin/"
  mkdir -p "$p/licenses/cvc5"
  cp -r "$deps"/cvc-static/{COPYING,licenses} "$p/licenses/cvc5/"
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
  if [[ -n ${RIDGE_DARWIN_LINK:-} ]]; then cp "$deps/libz3.dylib" "$p/lib/"; else cp -L tools/z3py/z3/lib/libz3.so.4.14 "$p/lib/"; fi
  tar --sort=name --mtime=@0 --owner=0 --group=0 -C "$p" -cf - bin lib modules licenses | gzip -n >"$tmp/data.gz"
fi
size=$(wc -c <"$tmp/data.gz" | tr -d ' ')
id=$(shasum -a 256 "$tmp/data.gz" | cut -d' ' -f1)
printf 'RIDGE1:%s:' "$id" >"$tmp/section"
cat "$tmp/data.gz" >>"$tmp/section"
cp distribution/{main.blood,cli.blood,package.blood} "$tmp/launcher/"
printf 'namespace bundle\nfn archiveSize()->u64 {%s}\nfn archiveId()->str {"%s"}\n' "$size" "$id" >"$tmp/launcher/payload.blood"
if [[ -n ${RIDGE_DARWIN_LINK:-} || $(uname -s) == Darwin ]]; then
  # Add the payload before the Apple linker creates its ad hoc signature.
  export RIDGE_SECTION="$tmp/section"
  if [[ $(uname -s) == Darwin ]]; then export BLOOD_CC="$ROOT/distribution/ridge-clang"; fi
fi
(cd "$tmp/launcher" && blood pkg lock --offline && blood build "${target[@]}" --frozen --release --opt 3 --lto full -o "$tmp/stub")
if [[ -n ${RIDGE_DARWIN_LINK:-} ]]; then
  for image in "$tmp/stub" "$p/bin/"* "$p/lib/libz3.dylib"; do
    file "$image" | grep 'Mach-O 64-bit .*arm64'
  done
  for image in "$tmp/stub" "$p/bin/ridge-core" "$p/bin/ridge-rpc"; do
    llvm-otool-18 -l "$image" > "$tmp/commands"
    grep -q 'cmd LC_CODE_SIGNATURE' "$tmp/commands"
  done
  llvm-otool-18 -L "$p/bin/ridge-core" | grep -F '@loader_path/../lib/libz3.dylib'
  llvm-otool-18 -l "$tmp/stub" > "$tmp/commands"
  grep -q 'sectname __payload' "$tmp/commands"
  grep -q 'segname __RIDGE' "$tmp/commands"
  offset=$(awk '/sectname __payload$/ {found=1} found && $1=="offset" {print $2;exit}' "$tmp/commands")
  test -n "$offset"
  cmp -n "$(stat -c %s "$tmp/section")" "$tmp/section" "$tmp/stub" 0 "$offset"
  mv "$tmp/stub" runs/ridge-macos-arm64
elif [[ $(uname -s) == Darwin ]]; then
  codesign --verify --strict "$tmp/stub"
  mv "$tmp/stub" runs/ridge
else
  cat "$tmp/stub" "$tmp/section" >"$tmp/ridge"
  chmod 755 "$tmp/ridge"
  mv "$tmp/ridge" runs/ridge
fi
