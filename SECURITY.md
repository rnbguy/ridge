# Security

Ridge is alpha software. Security fixes target the current main branch. Older alpha builds have no maintenance commitment.

## Reporting privately

Contact the maintainer through the [profile](https://ranadeep.in/). If a private channel is unavailable, open a [public issue](https://github.com/rnbguy/ridge/issues/new) asking only for a private contact. Keep details, inputs and traces out of the issue.

Once a private channel is established, send the affected version, platform, impact and a minimal reproduction with secrets removed. Coordinate disclosure with the maintainer.

## Running Ridge

- Run untrusted specifications in an isolated environment with CPU, memory and time limits. Keep RPC on loopback.
- Treat traces and share links as sensitive. Anyone with a link can recover its contents.
- Check release checksums. A checksum downloaded beside a binary detects corruption but does not independently authenticate the publisher.
- Independently validate safety-critical conclusions. A bounded pass and an exhaustive proof have different scopes.
