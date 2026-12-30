# Ridge RPC

The native server is separate from the browser worker. It uses Blood's official grpc, proto, http and jsonrpc packages pinned by the workspace package.lock. The service runs the Ridge Blood binary in a fresh private directory for each operation, with in-memory TLA+ sources. It never invokes Apalache as a backend. The test tools grpcurl and curl are external clients.

From the repo root run the following commands.

```bash
source ./env.sh
export RIDGE_BIN="$ROOT/ridge"
(cd rpc && blood pkg fetch --frozen && blood check && blood lint && blood test ridge_rpc --engine native --frozen)
(cd rpc && blood build --release --opt 3 --lto full -o ../ridge-rpc)
./ridge-rpc server --server-type=checker --port=8822
# In another terminal, with env.sh loaded
./ridge-rpc server --server-type=explorer --port=8823
```

These are development servers. Each binds only to loopback. Keep them private. They have no authentication, transport encryption, hard memory isolation or production concurrency guarantees. They require Linux, mktemp, rm, timeout, the installed Ridge dependencies and a trusted caller. Jobs have a 30 second process cap and a maximum bound of 100. Model requests are synchronous. An idle gRPC connection can occupy the accept loop for 30 seconds.

## Shai

Use the original schemas under tools/reference/shai/src/main/protobuf. Clients use unary HTTP/2 with plaintext prior knowledge. CmdExecutor implements ping and run. TransExplorer implements ping, openConnection and loadModel. Connection IDs are UUIDs and are checked before parsing a model. The adapter returns a parsed module. It retains IDs in memory and does not provide a long-lived solver through this service.

```bash
schema="$ROOT/tools/reference/shai/src/main/protobuf"
grpcurl -plaintext -import-path "$schema" -proto cmdExecutor.proto -d '{}' \
  127.0.0.1:8822 shai.cmdExecutor.CmdExecutor/ping
```

run accepts PARSE, TYPECHECK, CHECK and TLA. The config field is a JSON string containing an in-memory source object with kind, content, format and aux. Accepted checker fields are init, next, length, inv and smt-encoding. A failed check can carry ITF counterexamples. TLA returns the validated input. The ApalacheIR exporter is partial. Diagnostic payloads, defaults, cancellation, concurrent streams, normalized TLA output and type metadata still need compatibility work.

## Explorer

POST JSON-RPC 2.0 requests to /rpc. Use one request per HTTP call. loadSpec accepts Base64 TLA+ sources, init, next and invariants. Input must be typed. The first source is the root module. Snapshots belong to a session. Keep the sessionId and snapshotId from the response.

```bash
curl -sS -H 'Content-Type: application/json' --data \
  '{"jsonrpc":"2.0","id":1,"method":"health","params":{}}' http://127.0.0.1:8823/rpc
```

| Method | Scope |
|---|---|
| health, loadSpec, disposeSpec | In-memory session registry. 128 live sessions, 2048 snapshots per session. |
| assumeTransition, nextStep | Top-level Init and Next disjunctions, zero-based choices. A disabled branch leaves the previous snapshot available. |
| checkInvariant | State or action predicates checked at the requested step on the selected symbolic prefix. |
| rollback, compact | Restore a prefix or replace its suffix by a scalar state selected from a model. |
| assumeState | Boolean and signed machine-integer ITF equalities at committed scalar states. |
| query, nextModel | State and trace, or an individual state variable as the projection. Enumeration excludes prior scalar values. Arbitrary exported operator expressions are pending. |
| applyInOrder | Ordered session operations, stops at first failure. |

Each check reconstructs the symbolic prefix. A new satisfying assignment may be selected on the next query. This differs from a persistent incremental context. Nested action decomposition, metadata labels, query operators, user-supplied exports, full JSON-RPC batches, notifications, arbitrary structured state constraints and multi-client scheduling remain incomplete. The internal --ridge-path and --ridge-at-depth switches restrict a query to a specific history. Never use an Explorer response as a proof over all paths.

Shai CHECK accepts additional checker fields `temporal` (an array of property names), `cinit` and `no-deadlock`. One check submits both lists to the [property scheduler](../research/obligations.md). The response includes the shortest reported counterexample, with ties resolved in request order within each list and invariants first. These options apply to unary model checking. Explorer sessions still use their own transition API.
