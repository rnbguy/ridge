# Upstream protocol regression suite

The suite stages isolated copies of nine original Tendermint and IBC models. The [manifest](models) selects the module, invariant and symbolic bound. [Source revisions](revisions) identify upstream snapshots. The runner checks the [input hashes](inputs.sha256) before each run. It stores logs and generated files under a fresh output directory.

## Results on 29 December 2026

Ridge checked eight invariants through the requested bounds and found the expected relay witness at depth two. The [optimized Blood build](https://github.com/rnbguy/ridge/commit/084d7e2) ran on a two-vCPU Linux VM. Times are wall seconds for one completed run. The [measurements](results.tsv) use the same pinned inputs and limits across runs. See also the [replay results](controls.tsv).

| Model | Ridge bounded | Apalache | TLC exhaustive | sTLA+ exhaustive |
|---|---:|---|---:|---:|
| Fast sync | 1.69 | Old annotations | 12.60 | 1.08 |
| Single chain | 5.87 | Types | Timeout | Timeout |
| Two chains | 13.56 | Types | Timeout | Timeout |
| Token transfer | 0.74 | Types | Timeout | 0.87 |
| IBC core | 1.59 | Types | Timeout | Timeout |
| Packet delay | 18.27 | Types | Timeout | 0.67 |
| Light client, tendermint-rs | 0.34 | Old annotations | Infinite range | Infinite range |
| Light client, tendermint | 0.56 | Old annotations | Infinite range | Infinite range |
| Relay | 2.28 (witness) | Missing type | Timeout | Timeout |

The relay suite negates the occurrence of a successful positive-amount transfer to generate a test. Ridge found an OnRecvPacket step followed by SendTransfer with amount 1 and no error. TLC and sTLA+ replayed the two transitions against the original model. This is expected behavior.

Packet delay approached the time limit and timed out in two earlier runs. Timings depend on machine load. The explicit checkers explore without a depth limit, so these numbers measure different workloads. A bounded pass cannot rule out a deeper violation.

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

The controls command adds a deliberately false invariant to copies of the eight bounded cases. It requires a violation at depth one and replays each trace with TLC and sTLA+. Fast sync changes turn, five IBC controls advance the first chain, and the light clients increment the probe count. The ninth replay uses the original relay property.

The light-client replays need a model-specific test adapter. Both explicit engines fail when enumerating functions into Int. After Ridge generates each trace, the adapter restricts positive existential binders in replay copies to values from that edge. It uses validator sets, commits and timestamps from the blockchain, the recorded clocks and the fetched block. It retains the original domain membership checks. This validates a concrete witness only. The original bounded runs never use the adapter.

The separate end-to-end suite compares flattened and instantiated specifications, checks the shorter safe prefix, replays both engines' violating traces and deliberately corrupts a transition. Both explicit engines must reject the corrupted witness.
