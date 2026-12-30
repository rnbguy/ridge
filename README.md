# Ridge

[Open the editor](https://ranadeep.in/ridge/) · [Downloads](https://github.com/rnbguy/ridge/releases) · [Supported features](COVERAGE.md)

Ridge checks TLA+ specifications for counterexamples. The symbolic checker is written in Blood. The browser editor also supports a subset of Quint and explicit checking with sTLA+.

**Alpha.** A bounded pass covers only the requested number of steps. A timeout or unsupported expression leaves the question open.

> **Known correctness issues** — Linux v0.1.0-alpha.3 and the audited build can report success when a local operator shares a standard name or a TLC override replaces a selected entry point. Some configuration and sequence checks can also emit invalid counterexamples. [See the affected cases and independent checks](research/audit-9ef270f/README.md).

## Try it in a minute

Open the editor, choose **Countdown** and run the check. Follow the values in the trace to find the first state that breaks the invariant. The editor runs locally in your browser.

Download the [alpha package](https://github.com/rnbguy/ridge/releases) for your machine. GitHub lists a SHA-256 digest alongside each asset.

| Platform | Download |
|---|---|
| Linux x86-64 | `ridge-linux-x86_64` |
| Linux ARM64 | `ridge-linux-arm64` |
| macOS Apple silicon | `ridge-macos-arm64` |

On Linux, use the matching filename in this command.

```sh
install -Dm755 ridge-linux-x86_64 "$HOME/.local/bin/ridge"
```

On macOS, run `chmod +x ridge-macos-arm64` and move it to a directory on your PATH as `ridge`. The alpha uses local ad hoc signing without Apple notarization.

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
