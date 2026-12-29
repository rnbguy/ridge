# Upstream protocol regression suite

The suite stages isolated copies of nine original Tendermint and IBC models. The [manifest](models) selects the module, invariant and symbolic bound. [Source revisions](revisions) identify upstream snapshots. The runner checks the [input hashes](inputs.sha256) before each run. It stores logs and generated files under a fresh output directory.

## Results on 29 December 2026

Ridge completed five of the nine original inputs on a two-vCPU Linux VM, up from zero on alpha.2. The table shows one process per case using optimized Blood builds. Times are wall seconds for completed checks. See [CPU time, peak RSS and exit codes](results.tsv) and the [ten independent control replays](controls.tsv). Ridge timings use the optimized core from [0f5566f](https://github.com/rnbguy/ridge/commit/0f5566f). Unchanged peer results come from the same source snapshots and limits.

| Model | Ridge bounded | Apalache | TLC exhaustive | sTLA+ exhaustive |
|---|---:|---|---:|---:|
| Fast sync | 1.63 | Old annotations | 13.90 | 0.79 |
| Single chain | 5.72 | Types | Timeout | Timeout |
| Two chains | 7.64 | Types | Timeout | Timeout |
| Token transfer | 0.89 | Types | Timeout | 0.70 |
| IBC core | 3.30 | Types | Timeout | Timeout |
| Packet delay | Append product limit | Types | Timeout | 0.60 |
| Light client, tendermint-rs | Product limit | Old annotations | Infinite range | Infinite range |
| Light client, tendermint | Product limit | Old annotations | Infinite range | Infinite range |
| Relay | Product limit | Missing type | Timeout | Timeout |

Every completed original check found no violation within its scope. The timed-out searches have no verdict. Both explicit engines visited 68,288 distinct fast-sync states. The bounded result covers four transitions. Replay confirms a concrete trace for each control and cannot establish completeness of a safety result.

## Run on Linux

Use a [provisioned checkout](../../SETUP.md) with the reference tools, GNU time and util-linux. The following commands download four snapshots into a fresh directory. Reuse an existing source directory by setting `src` and skipping the loop.

```bash
set -euo pipefail
source ./env.sh
mkdir -p runs
work=$(mktemp -d "$ROOT/runs/protocols.XXXXXXXX")
src="$work/src"
while read -r repo revision; do
  dir="$src/${repo##*/}"
  mkdir -p "$dir"
  curl -fsSL "https://codeload.github.com/$repo/tar.gz/$revision" |
    tar -xz --strip-components=1 -C "$dir"
done < research/upstream/revisions

(cd checker && blood build --frozen --release --opt 3 --lto full -o "$work/core")
(cd parity && blood build --frozen --release --opt 3 --lto full -o "$work/parity")
export JVM_ARGS="-Xmx1800m -XX:ActiveProcessorCount=2" JVM_GC_ARGS="-XX:+UseSerialGC"
"$work/parity" upstream "$ROOT" "$work/core" "$work/run" "$src" ridge,apalache,tlc,stla | tee "$work/results.tsv"
"$work/parity" controls "$ROOT" "$work/core" "$work/run"
"$work/parity" e2e "$ROOT" "$work/core" "$work/replay"
```

For a quick Ridge run, replace the engine list with `ridge`. The control and replay stages also require the reference tools.

## Read the results

Each checker gets 20 seconds per model. The two symbolic engines check four transitions for fast sync and three for the other models. Ridge uses `--features=no-rows --infer-missing`. Apalache uses its default type system. TLC and sTLA+ use one worker with deadlock checking disabled and no depth limit. The [previous audit](../informal-systems.md) also covers Apalache's no-rows mode.

A bounded pass requires the requested depth in the output. An explicit pass requires a completed search with an empty queue. Timeouts, rejected inputs and incomplete encodings earn no speedup. The regression command fails on lost expected verdicts, unexpected witnesses or signals. Known unresolved inputs stay visible in the table.

The controls command copies each successful Ridge model and adds a deliberately false invariant. It requires a first violation at depth one, then replays the ITF trace with TLC and sTLA+. In fast sync the turn changes from Peers to Node. In the four IBC controls the first chain advances from height one to two. These checks exercise original transitions independently of the original safety properties.

The separate end-to-end suite compares flattened and instantiated specifications, checks the shorter safe prefix, replays both engines' violating traces and deliberately corrupts a transition. Both explicit engines must reject the corrupted witness.
