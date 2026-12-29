# Native multicore results

29 December 2026 · two vCPUs · Blood 0.0.26 release, optimization 3, full LTO · Z3 4.14.1

Elapsed milliseconds include process startup. Ridge columns show the median of three fresh processes after one warm-up, rotating the order of the checking modes. Each peer ran once. The baseline uses one adaptive search. Threads sets both Z3 thread counts to two. Portfolio races adaptive and threshold with one solver thread each.

| Model | Depth | Baseline | Threads | Portfolio | Apalache | TLC | sTLA+ |
|---|---:|---:|---:|---:|---:|---:|---:|
| TwoPhase 4 TMCommittedEx | 9 | 310 | 1339 | 334 | 3695 | 748 | 26 |
| TwoPhase 5 TMCommittedEx | 11 | 1246 | 5796 | 1341 | 11809 | 1036 | 27 |
| TwoPhase 4 RMAllCommittedEx | 13 | 1438 | 4492 | 1410 | 11765 | 1321 | 25 |
| RaftElection 5 NoLeader | 4 | 302 | 720 | 310 | 2145 | 637 | 24 |

All four cases produced witnesses. Both explicit engines replayed all 36 measured Ridge traces at the expected depths. They explore finite graphs with one worker in the comparison. The symbolic engines use the listed bounds. RaftElection models one term and equal logs.

For 64 SharedChoice simulations through depth 12 with Coherent and seed 42, serial Ridge took 432 ms and two workers took 304 ms (1.42×). Apalache took 6375 ms, TLC 478 ms and sTLA+ 19 ms. Sampling strategies differ across tools. These measurements do not establish equal coverage or a safety proof.

Two simulation workers helped on this fixture. Extra Z3 threads increased latency. The portfolio differences were small relative to run-to-run variation. Keep all three modes opt-in.

## Reproduce

Follow the [optimized build instructions](README.md) and use the same shell. Change the engine order across trials. Use the same one-worker reference versions as the compatibility suite (Apalache 0.63.0, TLC 1.8.0 and sTLA+ 1.13.0).

```sh
out=$(mktemp -d "$ROOT/runs/cpu.XXXXXXXX")
head -4 research/cases.txt >"$out/check"
echo "SharedChoice small Coherent 12" >"$out/sim"
runs/parity protocols "$ROOT" "$ROOT/runs/core" "$out/checks" "$out/check" adaptive,threads,portfolio,tlc,stla,apalache
runs/parity protocols "$ROOT" "$ROOT/runs/core" "$out/paths" "$out/sim" sim1,sim2,sim-tlc,sim-stla,sim-apalache
```
