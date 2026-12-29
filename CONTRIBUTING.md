# Contributing to Ridge

Start with [setup](SETUP.md). For a checker fix, reduce the failure to a small typed TLA+ module. Include the command, expected result and actual result. Remove private specifications and paths before posting.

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
- For performance claims, compare optimized builds on identical inputs. Record versions, limits, warmups and raw trials.
- For a durable design choice, add a short [decision record](docs/adr/README.md). Update examples affected by the change.

Use the [security policy](SECURITY.md) for sensitive reports.
