#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
root=$PWD
tmp=$(mktemp -d)
pid=
cleanup() {
  if [[ -n "$pid" ]]; then kill -- "-$pid" 2>/dev/null || true; wait "$pid" || true; pid=; fi
}
trap 'cleanup; rm -rf -- "$tmp"' EXIT
cp runs/ridge corpus/{RelationLength,PolySum,BoundIR,PackageOption}.tla examples/NatCounter.tla corpus/Scope{Leaf,Middle,Root}.tla corpus/OneStep.tla corpus/GuardedFold.tla evidence/ship/Indexed{Identity,Mismatch}.tla "$tmp/"
cd "$tmp"
# A corrupt embedded archive must not create a runnable cache entry.
cp ridge broken
truncate -s -1 broken
if env -i HOME="$tmp" PATH=/usr/bin:/bin ./broken --version >invalid.log 2>&1; then
  exit 1
fi
grep -q 'payload verification or extraction failed' invalid.log
test -z "$(ls -A .cache/ridge)"
ln -s ridge apalache
run=(env -i HOME="$tmp" PATH=/usr/bin:/bin ./apalache)
"${run[@]}" --version &
first=$!
"${run[@]}" typecheck NatCounter.tla
wait "$first"
"${run[@]}" check --inv=Inv --length=1 PackageOption.tla
"${run[@]}" check --relational --no-deadlock --length=2 --inv=Inv RelationLength.tla |grep -F 'No violation through 2'
"${run[@]}" check --no-deadlock --length=1 --inv=Inv PolySum.tla |grep -F 'No violation through 1'
"${run[@]}" typecheck --output=BoundIR.json BoundIR.tla
"${run[@]}" check --no-deadlock --length=2 --inv=Inv --profiling=true --out-dir=measured BoundIR.json |grep -F 'No violation through 2'
grep -q 'search_ns' measured/profile.tsv
"${run[@]}" check --inv=Inv --length=1 GuardedFold.tla |grep -F "No violation through 1"
"${run[@]}" typecheck IndexedIdentity.tla
status=0
"${run[@]}" typecheck IndexedMismatch.tla 2>diagnostic || status=$?
test "$status" = 120
grep -q "Type mismatch" diagnostic
"${run[@]}" parse NatCounter.tla >parse.xml
grep -q '<RootModule>' parse.xml
"${run[@]}" --out-dir "dir with spaces" check --inv Inv --length 1 NatCounter.tla
"${run[@]}" test OneStep.tla Before Act After
for action in Act Blocked; do
  status=0
  post=Wrong
  if [[ $action == Blocked ]]; then post=After; fi
  "${run[@]}" test --out-dir="$action" OneStep.tla Before "$action" "$post" || status=$?
  test "$status" = 12 && test -s "$action/violation.itf.json" || exit 1
done
grep -q Deadlock Blocked/violation.itf.json
for solver in z3 cvc5; do
  status=0
  "${run[@]}" check --smt-solver="$solver" --length=4 --inv=Inv --out-dir="$solver" NatCounter.tla || status=$?
  test "$status" = 12 && test -s "$solver/violation.itf.json" || exit 1
done
setsid "${run[@]}" server --server-type=explorer --port=19823 &
pid=$!
curl -fsS --retry 4 --retry-connrefused -H 'Content-Type: application/json' --data '{"jsonrpc":"2.0","id":1,"method":"health","params":{}}' http://127.0.0.1:19823/rpc |grep result
cleanup
if command -v grpcurl >/dev/null; then
  setsid "${run[@]}" server --port=19822 &
  pid=$!
  sleep 0.4
  grpcurl -plaintext -import-path "$root/tools/reference/shai/src/main/protobuf" -proto cmdExecutor.proto -d '{}' 127.0.0.1:19822 shai.cmdExecutor.CmdExecutor/ping
  cleanup
fi
status=0
"${run[@]}" check --inv=BeforeFive --length=3 --out-dir=scope ScopeRoot.tla || status=$?
test "$status" = 12 && test -s scope/violation.itf.json || exit 1
status=0
"${run[@]}" check --inv=PrivateTest ScopeRoot.tla || status=$?
test "$status" = 255
echo PASS
