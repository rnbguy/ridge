# 0005 · Share the checker between native and browser builds

Accepted · 2026-12-29 · Retrospective

## Context

The editor needs to run checks locally. A second implementation of TLA+ semantics in the browser would require a separate validation effort.

## Decision

Build the Blood checker for native Linux and WebAssembly. Reuse sTLA+ parsing and Z3 on each platform. Keep browser interactions, the worker and the editor in TypeScript. Preserve the explicit sTLA+ option as a separate user choice.

## Consequences

Native and browser hosts still differ in resource limits, file handling and available commands. Run the [browser suite](../../web/browser.test.mts) on the generated site. Keep share payloads local until the user chooses to send a link.
