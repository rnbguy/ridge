# Ridge · alpha

[Open the editor](https://ranadeep.in/ridge/) · [Linux prereleases](https://github.com/rnbguy/ridge/releases) · [CI](https://github.com/rnbguy/ridge/actions)

Ridge is an experimental bounded TLA+ checker written in Blood. This is a partial implementation. Treat every successful result as bounded. See [coverage](COVERAGE.md), [setup](SETUP.md) and [differential testing](PORTING.md).

See [the ordered release backlog](ROADMAP.md) and [the native RPC commands](rpc/README.md). Use the three experimental SMT selectors with `--smt-encoding=oopsla19`, `--smt-encoding=arrays` or `--smt-encoding=funArrays`.

The [Linux x86-64 build](distribution/README.md) includes the checker, solver libraries and both RPC modes. Download the executable and SHA256SUMS from the same prerelease, verify with `sha256sum -c SHA256SUMS`, then run `install -Dm755 ridge-linux-x86_64 "$HOME/.local/bin/ridge"`.

## Using the installed checkout

```bash
cd ~/ridge
source ./env.sh
ridge test corpus/OneStep.tla Before Act After
ridge typecheck corpus/MC3_TwoPhaseTyped.tla
ridge check --inv=TMCommittedEx --length=8 --out-dir="$(mktemp -d)" corpus/MC3_TwoPhaseTyped.tla
ridge check --temporal=FalseLiveness --length=6 --out-dir="$(mktemp -d)" corpus/TemporalPropsOverActions.tla
ridge check --inv=TCConsistent --length=10 corpus/MC3_TwoPhaseTyped.tla
ridge fmt examples/NatCounter.tla
ridge highlight examples/NatCounter.tla
```

A bounded check returns 12 for a witness or an empty initial frontier (see the diagnostic) and 0 for no violation through the requested depth. Treat any other result as inconclusive. Use a fresh output directory for each violation to avoid overwriting violation.itf.json. The core accepts --key=value. The launcher also accepts separate values for known options. Other options include --init, --next, --cinit and --exact-deadlock (complete only on supported scalar encodings). Without a property the default run checks reachability of successive frontiers. It does not certify absence of deadlocks. Parse emits SANY XML. The ir command emits the internal task as JSON. Replay emits a constrained TLA+ module to stdout.

## Build and test from source

```bash
source ./env.sh
distribution/build.sh
distribution/smoke.sh
```

The git tree omits tool binaries. The installed environment uses Blood 0.0.26, a shared workspace.blood and package.lock, official xml, verify, grpc, proto, http and jsonrpc packages, LLVM 18, sTLA+ 1.13.0 on PATH and Z3 4.14.1. Supply libz3.so under checker/lib for linking and the versioned shared object on LD_LIBRARY_PATH for execution. The build uses the native library distributed in the z3-solver wheel. No Python or JVM application runs in the checker. The reference JAR under tools/apalache is only for comparison.

## Architecture

See [algorithm changes and counterexamples](ALGORITHMS.md) for the infinite domain investigation, symbolic key aliasing, structured fairness and the APDieHarder optimization.


* checker/tree.blood and frontend.blood consume sTLA+ XML, resolve UIDs, inline definitions and lower expressions into a shared DAG. The CLI invokes stla as a subprocess.
* types.blood and infer.blood handle annotations, type variables, occurs checks and structural constraints. Operator specialization is incomplete for polymorphic modules.
* scalar.blood and compact.blood construct SMT for supported scalar and finite bit-set problems. arena.blood, lift.blood and relations.blood intern finite structured values and construct guarded alternatives. This can enumerate large products and has machine-integer limits. It does not reproduce the complete Apalache arena.
* portable.blood incrementally checks prefixes with Z3. main.blood declares the five native Z3 functions. driver.blood, tooling.blood and replay.blood implement the CLI, ITF output, formatting, highlighting and replay.
* web uses the same Blood solver driver in WASM. The browser host uses strict TypeScript for DOM, worker, sTLA+ runtime and Z3 memory interop. Browser checking is local. Stop terminates the worker. Multi-file imports are restricted to bundled modules.

## Browser editor

The editor caches the published build assets and examples for offline reload on supported browsers unless Data Saver is enabled. This downloads both checking backends. Close all existing tabs to activate a new cached build.


Choose **Share** in the top bar to copy a self-contained link. The versioned URL fragment holds the source, language, backend, example, mode, property and depth compressed locally with standard Brotli settings and encoded as Base64url. There is no project dictionary or external shortening service. Existing v1 DEFLATE links remain readable. The 2 MiB decoded limit and 512 KiB URL limit protect readers. The app does not run shared input automatically. Anyone with the link can read its contents. Keep sensitive source out of links.

Open [Ridge](https://ranadeep.in/ridge/). The default example checks Countdown with Ridge. Both languages have the same 11 lessons, including Starvation and Round robin in temporal mode. Choose **sTLA+ · Explicit** to explore a finite graph without a depth bound. The explicit configuration disables deadlock checking. Both engines run in a local worker with a 120-second limit. A stopped or inconclusive check gives no safety guarantee.

* Choose **Quint** to edit a single self-contained module with actions `init` and `step` and a named invariant or temporal property. The **TLA+** tab shows the generated module in a read-only editor. After a check, **Results** returns to the trace without rerunning it.
* The Quint frontend uses the official parser and analyzer. The Blood workspace under `quint/` adapts Quint Lab revision `fbc244a328d6a8391c8e3ef1aa22b1f00b1fe128`. It emits typed TLA+ for both backends. State variables support concrete integers, strings, Booleans, sets and closed records. Temporal expressions include always and eventually. Imports and unsupported expressions are outside this subset.
* Ctrl or Command + Enter runs a check. Escape leaves focus mode. Drafts stay in memory while switching examples. Download edits before leaving. The editor follows system colors by default.
* Browser hosts and styles are TypeScript with CodeMirror, IBM Carbon and IBM Plex. The upstream sTLA+ runtime is vendored with its license. Third-party bundle notices are served at dist/notices.txt.

## Local development

For a fresh machine, see [setup](SETUP.md). The installed checkout uses the following commands.

```bash
cd ~/ridge
source ./env.sh
(cd quint && blood check && blood test qcheck qir qtla qtrace qwasm --engine vm --frozen && blood lint)
(cd web && npm ci && npm run build:wasm && npm test)
```

The test command rebuilds the frontend and runs Chromium against port 8000. The upstream corpus originates from Apalache. Paired lessons live in examples and quint/examples. See the licenses in those directories.

## Release process

Main and pull requests run the frozen Blood workspace, optimized Linux bundle tests and an offline browser check. Only main deploys the static editor under `/ridge/`. A version tag such as `v0.1.0-alpha.1` publishes a GitHub prerelease with the single-file Linux executable and SHA-256 checksum. Generated binaries and web bundles are excluded from Git.
