# Representation experiments

See [multicore measurements and reproduction steps](multicore.md).
See the [upstream protocol regressions](upstream/README.md) for the latest results on Tendermint and IBC.
See the [Tendermint and IBC audit](informal-systems.md) for the limits of these results on upstream models.

Ridge can keep an entire map behind a selector or use that selector to guard its individual entries. An experimental planner chooses at each frame. It keeps past frames intact.

## Try one check

Use a [provisioned checkout](../SETUP.md). The following commands build optimized binaries with the pinned Blood toolchain.

```sh
source ./env.sh
mkdir -p runs
(cd checker && blood build --frozen --release --opt 3 --lto full -o "$ROOT/runs/core")
(cd parity && blood build --frozen --release --opt 3 --lto full -o "$ROOT/runs/parity")
runs/core check --representation=adaptive --profiling=true --length=5 --inv=Coherent --out-dir="$(mktemp -d)" research/SharedChoice.tla
```

Look at the reported **plan** before comparing runtimes. Ineligible queries keep the existing path. A request for an adaptive run does not establish that it used adaptive factoring.

| Mode | Choice |
|---|---|
| default | Existing dispatch, including legacy packed paths |
| fixed | Merge each eligible collection at every frame |
| threshold | Merge when alternatives exceed map width or two set alternatives |
| adaptive | Factor broad collections early. For smaller ones, estimate branching work using direct property dependencies, distinct values, active guards and the previous view. |

The score is an uncalibrated cost estimate. It does not learn from the solver. Every plan must retain the same joint choices. Read the [preservation argument](preservation.md) and [decision](../docs/adr/adr-0002-guarded-views.md).

## Run the protocol comparison

The runner uses the repository's [reference tools and fixtures](../PORTING.md) and [Diego Ongaro's Raft specification](https://github.com/ongardie/raft.tla/tree/6ecbdbcf1bcde2910367cdfd67f31b0bae447ddd), distributed separately under CC BY 4.0. Run the following in the same shell.

```sh
mkdir -p runs/protocols
curl -fsSL https://raw.githubusercontent.com/ongardie/raft.tla/6ecbdbcf1bcde2910367cdfd67f31b0bae447ddd/raft.tla -o runs/protocols/raft.tla
run=$(mktemp -d "$ROOT/runs/research.XXXXXXXX")
runs/parity protocols "$ROOT" "$ROOT/runs/core" "$run/cases" research/cases.txt adaptive,fixed,threshold,tlc,stla,apalache >"$run/cases.tsv"
runs/parity protocols "$ROOT" "$ROOT/runs/core" "$run/majority" research/majority.txt adaptive,tlc,stla,apalache >"$run/majority.tsv"
```

Each manifest row gives the module, variant, property and depth. Each invocation gets a fresh directory, a 45-second timeout and separate output logs. The TSV records observations. Inspect any timeout, error or unexpected result. Files are created beneath the supplied fresh run directory. Only use trusted manifests.

For validation, pass `runs/parity protocol-replay "$ROOT" "$ROOT/runs/core" "$run/witnesses.tsv"` a tab-separated manifest without a header. Each row gives the absolute case directory, module, invariant, expected violation depth, label and absolute ITF path. The validator checks the state count and runs constrained replays through TLC and sTLA+. Use a private copy because replay creates files in the case directory.

## Interpret the models

- TwoPhase varies the resource manager count. The negative invariants deliberately ask the checker to find a commit.
- Paxos starts from the annotated Apalache fixture. The majority variant replaces its one fixed quorum with all three pairs. NoProposal fails as soon as the first 2a message appears.
- RaftElection abstracts a single term with equal logs and atomic grants. The minority case deliberately permits two leaders. RaftBound runs four upstream steps. RaftSchedule constrains upstream Next to one nine-step successful election. These have different scopes.
- SharedChoice forces two entries to share a choice, updates one entry and resets the map. NoFour supplies a negative control.

Explicit checking uses one worker and disables deadlock checking. The symbolic bound generally does not limit the explicit search. Compare policies on identical inputs, separate warmups and run timings without other CPU-intensive jobs.
