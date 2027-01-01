# Ridge

[Open the editor](https://ranadeep.in/ridge/) · [Downloads](https://github.com/rnbguy/ridge/releases) · [Supported features](COVERAGE.md)

Ridge is a symbolic TLA+ model checker written in Blood. Use the Apalache-style CLI or check a specification locally in your browser. The editor also supports a subset of Quint and explicit checking with sTLA+.

**Ridge is in alpha.** A bounded pass covers only the reported depth. A timeout or unsupported expression leaves the question open.

## Try it in your browser

[Open the editor](https://ranadeep.in/ridge/), choose **Countdown** and run the check. Follow the trace to the first state that breaks the invariant.

## Releases and upgrades

**[Upgrade to Ridge v0.1.0-alpha.5](https://github.com/rnbguy/ridge/releases/tag/v0.1.0-alpha.5) and rerun affected checks.** Two confirmed errors in alpha.4 can hide counterexamples.

- With `--relational`, a [sequence that grows](corpus/RelationGrowth.tla) beyond its initial `Gen` capacity could incorrectly pass. Alpha.5 finds the violating two-element sequence at depth one.
- [Repeated constraints](corpus/SharedBindings.tla) on a state variable could incorrectly produce an empty initial state set. Run `ridge check --inv=Bad --length=2 --no-deadlock corpus/SharedBindings.tla` to see the corrected trace from `x = 1` to `x = 2`.

Alpha.5 also fixes [symbolic function domains and counterexample enumeration](research/independence/README.md#ridge-controls), extends [sequence and recursion support](research/sized.md) and bundles sTLA+ 1.37.0.

If you used alpha.3 or earlier, rerun checks you relied on. Alpha.4 fixed [R01–R05](research/soundness/README.md) and [R06–R13](research/audit-followup.md), including missed violations involving operator names or TLC overrides and invalid sequence counterexamples.

Download the executable for your platform from [GitHub Releases](https://github.com/rnbguy/ridge/releases). Compare the downloaded file’s SHA-256 digest with the one GitHub lists for that asset.

| Platform | Download |
|---|---|
| Linux x86-64 | `ridge-linux-x86_64` |
| Linux ARM64 | `ridge-linux-arm64` |
| macOS Apple silicon | `ridge-macos-arm64` |

On Linux, substitute the filename for your architecture.

```sh
install -Dm755 ridge-linux-x86_64 "$HOME/.local/bin/ridge"
```

On macOS, run `chmod +x ridge-macos-arm64` and move it to a directory on your PATH as `ridge`. The macOS executable uses ad hoc signing without Apple notarization.

## Check a specification

With Ridge on your PATH, try [NatCounter.tla](examples/NatCounter.tla) from this repository.

```sh
ridge typecheck examples/NatCounter.tla
ridge check --inv=Inv --length=4 --out-dir="$(mktemp -d)" examples/NatCounter.tla
```

The counter starts at 3 and decreases on every step. At step 4 it reaches −1, violating `x >= 0`. Expect exit code 12 and a trace. Exit code 12 can also mean an empty initial state, so read the diagnostic.

## Go further

- [Use the CLI and editor](docs/usage.md) or [explore the RPC interface](rpc/README.md).
- [Build from source](SETUP.md) and [contribute a change](CONTRIBUTING.md).
- [Explore design decisions](docs/adr/README.md) and [research experiments](research/README.md).
- [Report a security issue](SECURITY.md) or check the [MIT license](LICENSE) and [third-party notices](NOTICE.md).
