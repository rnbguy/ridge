# Tendermint and IBC compatibility audit

29 December 2026 · [Ridge alpha.2](https://github.com/rnbguy/ridge/tree/v0.1.0-alpha.2) · two vCPUs

See the [current upstream suite](upstream/README.md) for updated results on the nine original inputs.

**Ridge alpha.2 returned no verdict on the nine original inputs.** Fast sync hit the time limit. The remaining eight failed before completing a check. A fast rejection earns no speedup.

## Upstream cases

| Module | Invariant | Ridge | Apalache 0.63 | TLC 1.8 | sTLA+ 1.13 |
|---|---|---|---|---|---|
| [MC_1_0_4](https://github.com/informalsystems/tendermint-rs/tree/7d4a5859c0ef8555788bded1e8fe93a828237b12/docs/spec/fastsync/verification) | CorrectBlocksInv | Timeout | Old annotations | Pass 19.03 s | Pass 1.00 s |
| [MC4_3_correct](https://github.com/informalsystems/tendermint-rs/tree/7d4a5859c0ef8555788bded1e8fe93a828237b12/docs/spec/lightclient/verification) | CorrectnessInv | Missing type | Old annotations | Infinite range | Infinite range |
| [MC4_3_correct](https://github.com/tendermint/tendermint/tree/9d1be86031365f6f56668d2f5f0e7312eb8fef62/spec/light-client/verification) | CorrectnessInv | Ambiguous operator | Old annotations | Infinite range | Infinite range |
| MC_SingleChain | ICS02SingleChainInv | Ambiguous Init | Record types | Timeout | Timeout |
| MC_TwoChains | ICS02TwoChainsInv | Ambiguous Init | Record types | Timeout | Timeout |
| MC_IBCTokenTransfer | ICS20Inv | Record alias | Record types | Timeout | Pass 0.84 s |
| MC_IBCCore | IBCInv | Ambiguous Init | Record types | Timeout | Timeout |
| MC_IBCPacketDelay | Inv | Ambiguous Init | Record types | Timeout | Pass 0.79 s |
| [relay_tests](https://github.com/cosmos/ibc-go/tree/f4282c1723b055e05521482ddbed7173727e92eb/modules/apps/transfer/keeper/relay_model) | TestSendTransferPassInv | Missing type | Missing type | Timeout | Timeout |

The five unlinked IBC modules come from [ibc-rs v0.15.0](https://github.com/cosmos/ibc-rs/tree/4e83aae8afdc9a88a4a126df9d217812672b3992/docs/spec/tla). With `--features=no-rows`, Apalache rejected the client and delay types, rejected recursive Sum in the transfer model and reported an internal inliner error for Heights in MC_IBCCore. These outcomes need separate regression tests.

Both explicit engines explored 68,288 distinct fast-sync states through graph depth 15. TLC used 25.41 CPU seconds and 655 MiB peak RSS. sTLA+ used 0.99 CPU seconds and 343 MiB. Ridge's direct core retry used 19.95 CPU seconds and 37 MiB before timing out. The original process wrapper lost child usage when killed.

## Reproduce

From each model directory, set `model` and `inv` to the table entries and `k` to 4 for fast sync or 3 otherwise. Run in fresh scratch copies. The explicit configurations choose one invariant and disable deadlock checking. Explicit engines explore the graph without a depth limit. The symbolic checks use the stated transition bounds.

```sh
printf 'INIT Init\nNEXT Next\nINVARIANT %s\n' "$inv" > "$model.cfg"
timeout -k 2 20 ridge check --inv="$inv" --length="$k" "$model.tla"
timeout -k 2 20 apalache-mc check --inv="$inv" --length="$k" "$model.tla"
timeout -k 2 20 java -Xmx1800m -XX:ActiveProcessorCount=2 -cp "$TLC_JAR" tlc2.TLC -workers 1 -deadlock "$model"
timeout -k 2 20 stla tlc -workers 1 -deadlock "$model"
```

The timing harness ran each command once, using GNU time, a 3 GiB native address-space limit and 1,800 MiB JVM heap limit. Apalache used Serial GC and two visible processors. The optimized Linux launcher had a warm extraction cache.

## Additional controls

The [CometBFT timestamp models](https://github.com/cometbft/cometbft/tree/15e1d5cc5ffa456fcabf9f4d0d26982db0609d77/spec/consensus/proposer-based-timestamp/tla) reference ApaFoldSet, which the adjacent Apalache module lacks. With the newer module, Ridge failed on a record annotation. The fixed-proposer explicit control generated zero initial states. Treat it as inconclusive.

Smaller models using the original TwoThirds, IsCorrectPower and SubtractCoins operator bodies check the harness. All four engines accepted the typed positive controls and found both deliberately false properties after three transitions. These controls cover isolated operations only.
