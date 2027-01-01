# Native Ridge packages

[Install the native package](../README.md#releases-and-upgrades) for your platform. The launcher extracts its dependencies on first use. Check [Apalache compatibility](../COVERAGE.md) before using a temporary alias. Keep upstream available for comparison.

```bash
alias apalache="$HOME/.local/bin/ridge"
alias apalache-mc="$HOME/.local/bin/ridge"
apalache check --inv=Inv --length=4 examples/NatCounter.tla
apalache typecheck examples/NatCounter.tla
apalache test corpus/OneStep.tla Before Act After
apalache server --server-type=explorer --port=8823
```

Bash expands aliases in interactive shells. For a script use the absolute path or a symlink in a dedicated PATH directory. The launcher accepts both --key=value and a separate argument for recognized value options. It moves global options after the command for the core parser. Unknown flags still reach the selected implementation. The supported server modes and limits are in [RPC](../rpc/README.md). Terminate the whole process group when supervising a server. The launcher waits for its child and does not forward arbitrary signals.

## Contents and platform

The `test` command requires an enabled step and checks its postcondition at the destination. A terminal destination is valid. For deadlock freedom, use [`check --exact-deadlock`](../docs/usage.md#scope-and-diagnostics) on supported scalar or structured transitions. Witness choices and output files may differ from Apalache.

The optimized launcher includes a compressed tar archive with the core checker, RPC server, sTLA+ 1.37.0, TLA+ modules, Z3 4.14.1, cvc5 and selected shared libraries, and dependency notices. Blood 0.0.26 resolves xml, verify, grpc, proto, http and jsonrpc through the checked-in manifests and locks. The sTLA+ binary is pinned separately in [setup](../SETUP.md) and verified again during packaging. The Z3 C API and cvc5 executable remain native dependencies. Running the bundle does not require the checkout, a JRE, Node, Python, Blood, or internet access.

On Linux, use an Ubuntu 24.04 compatible system with glibc, libstdc++, libgcc, GMP, coreutils, gzip and GNU tar. Use a private, writable, executable HOME or absolute XDG_CACHE_HOME on a trusted local filesystem. Avoid colons in the cache path. The first run verifies the archived SHA-256 digest and atomically installs about 93 MiB into a content-addressed directory under `$XDG_CACHE_HOME/ridge` or `$HOME/.cache/ridge`. The digest detects accidental corruption. It does not authenticate the publisher. Later launches trust the private cache. Remove the corresponding cache directory while Ridge is stopped to force re-extraction. Do not redistribute before reviewing the bundled licenses and source obligations.

## Release cadence

Group changes on `main` until the published build is materially behind. A confirmed missed violation, a substantial new checking capability or several accumulated improvements can justify a release. Routine commits stay on `main` until the next milestone.

Update the [upgrade guidance](../README.md#releases-and-upgrades) and tag the release commit. The [tag workflow](../.github/workflows/ci.yml) tests the three native packages and the browser build before publication. Verify the published assets and include any checks users should rerun in the release notes.

## Reproduce

On ARM64, run `distribution/arm.sh`, `distribution/build.sh` and `distribution/arm-smoke.sh` in a fresh checkout. The ARM packages use static cvc5 1.5.0. The macOS package uses a relative library path and ad hoc signing.

### Cross-compile for Apple silicon on Linux

Ordinary pushes and pull requests use Linux runners. Ubuntu x86-64 builds a second package targeting macOS ARM64. Ubuntu ARM64 builds and exercises Linux ARM64. The main Ubuntu x86-64 job runs the workspace, RPC, solver, browser and editor checks.

On a clean Ubuntu 24.04 x86-64 checkout with Clang 18, LLVM 18 and LLD 18 installed, run the following commands.

    distribution/bootstrap.sh --blood-only
    distribution/build.sh --macos-arm64
    file runs/ridge-macos-arm64

Blood targets aarch64-apple-darwin. The linker uses the [Zig Darwin system library stub](https://github.com/ziglang/zig/blob/0.14.1/lib/libc/darwin/libSystem.tbd) and a link-only copy of Z3 with a loader-relative install name. The package carries the original Apple Silicon dylib. LLD embeds the compressed payload before applying the ad hoc signature. The Linux job checks the architecture, signature commands, Z3 load path and payload section. It cannot execute the Mac binary.

Release tags and manual runs download that same artifact onto an Apple Silicon runner. They verify signatures and exercise the solvers and parallel checks. A failed or unallocated native job blocks publication. The default host is macos-26. To try the older host without publishing a release, run the following from the repository.

    gh workflow run ci.yml --ref main -f macos_runner=macos-15

For a capacity failure before any step starts, rerun the failed job with gh run rerun RUN_ID --failed. Check the logs first if a build or test actually ran.


### Native builds

After [provisioning](../SETUP.md), run these commands at the repository root.

```bash
distribution/build.sh
distribution/smoke.sh
install -Dm755 runs/ridge "$HOME/.local/bin/ridge"
```

The smoke test checks two racing cold launches, an alias symlink, spaces in arguments, both solvers and Explorer. Install grpcurl on PATH for the Shai ping. The smoke test uses loopback ports 19822 and 19823. Run `distribution/check.sh` for the integrated build, differential checks and browser tests on a provisioned test checkout. It writes generated web assets and uses port 19825. For the timing sweep, build runs/parity per SETUP.md and run `distribution/bench.sh` with GNU time installed and no other intensive workloads.

For rollback, choose a verified build that includes the [correctness fixes](../README.md#releases-and-upgrades). Restore the Pages build by reverting the relevant commit and letting CI rebuild it.

## Blood workspace

The root workspace.blood lists nine local packages, including the five adapter packages. The root package.lock pins ten external dependencies. RPC grants are scoped to their existing dependency paths. Run these commands from the root after sourcing ./env.sh.

```bash
blood pkg fetch --frozen
blood pkg why grpc
blood pkg why xml
blood check --frozen
blood test ridge parity qcheck qtla qtrace qir qwasm bundle --engine vm --frozen
RIDGE_BIN="$PWD/ridge" blood test ridge_rpc --engine native --frozen
```

The WASM build stages workspace sources and the same lock in a temporary directory to change linker flags locally. The self-extracting launcher is generated in a separate directory after the payload is hashed. Its generated package has zero dependencies and locks offline. The RPC and core packages build from the root workspace.
