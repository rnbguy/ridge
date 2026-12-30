# Contributing to Ridge

Start with [setup](SETUP.md). For a checker fix, reduce the failure to a small typed TLA+ module. Include the command, expected result and actual result. Remove private specifications and paths before posting.

## Test first

1. Reproduce the failure on the existing binary. Write the smallest failing Blood test and a nearby positive control before editing the checker.
2. For stateful changes, specify the behavior in a small TLA+ model. Check it with TLC, Apalache and sTLA+ wherever supported. Include a deliberately wrong variant that the oracle must reject.
3. Drive the packaged executable from reachable model states. Check the first failing frame, trace values, loop and property identity when applicable. Vary equivalent inputs such as order, encoding or configuration source.
4. Implement the general rule in Blood. Repeat the same tests and keep the regression in CI. Record unsupported cases, scope differences and timeouts separately. Investigate disagreements using the language semantics and independent controls.

See the [property scheduling example](research/obligations.md) for executable commands.

## Local checks

```sh
source ./env.sh
blood check --frozen
blood lint --frozen --dead
blood test ridge parity qcheck qtla qtrace qir qwasm bundle --engine vm --frozen
```

Use Blood for the checker and experiment logic. Keep browser code in strict TypeScript. Match nearby formatting. Use the workspace manifest and lockfile. Keep binaries, caches and raw runs outside Git.

## Pull requests

- Explain the observable change and link a regression test. Include a passing case and a failing one.
- For semantic changes, run `distribution/check.sh` after provisioning the [reference fixtures](PORTING.md). Inspect mismatches individually. Never regenerate expected results from Ridge.
- Replay counterexamples against the original specification. Report unknowns, timeouts and unsupported inputs separately.
- Keep upgrade advice in [Releases and upgrades](README.md#releases-and-upgrades). Link to it from other guides. Keep historical reports tied to the builds they tested.
- For performance claims, compare optimized builds on identical inputs. Record versions, limits, warmups and raw trials.
- For a durable design choice, add a short [decision record](docs/adr/README.md). Update examples affected by the change.

Use the [security policy](SECURITY.md) for sensitive reports.
