# Ridge compatibility with Apalache 0.63.0

This is an experimental Blood checker. A command matching a documented status can still emit different diagnostics, inferred types, solver results on related inputs or a different trace. See [differential testing](PORTING.md).

🟢 means the stated tests pass. 🟡 means useful implementations with limits. 🔴 means an open gap or disagreement.

| Status | Capability | Observed behavior and limits |
|---|---|---|
| 🟢 | CLI status tests | All 17 parse, 75 typecheck and 2 simulation cases. 237 of 250 check statuses. All 236 expected successes across commands. Ridge also checks 11 unsupported recursion cases and TestFolds. |
| 🟢 | Front end | sTLA+ SANY XML with UID resolution, inlining, operator arguments, selected instances and aliases. 71/71 Snowcat statuses, including 40 formerly rejected positive examples. 14/14 documentation statuses, 13 of which are rejections. |
| 🟡 | Upstream protocols | [Nine original Tendermint and IBC inputs](research/upstream/README.md). Legacy annotations and inferred state types require explicit options. |
| 🟡 | Type system | @type and @typeAlias, structural inference, polymorphic operator forwarding, fresh call-site instantiation, checking of unused definitions, occurs checks, records, row variables and variants. More tests needed for polymorphic generalization, precise rows, nested imports and diagnostics. |
| 🟡 | Expressions | Finite sets and nested sets, tuples, records, variants, folds, sequence operators, function spaces, updates, CASE, guarded finite recursion, mutually recursive operators and MapThenFoldSet. Direct reads of recursive Int and Nat functions unfold concrete arguments up to 32 active calls. Symbolic unbounded arguments, recursive function values over infinite sets and general partial applications remain open. |
| 🟡 | Symbolic representation | Interned cells, finite alternatives, bit sets, SMT integers, guarded membership, shared map choices, finite nested functions and bounded generated integer sequences. Costly products and integer limits remain. The three --smt-encoding values support selected shapes. Integer sets can use characteristic arrays and integer function reads can use store/select. For structured values indexed by symbolic integers, arrays select a row whose contents remain in the arena. Direct recursive reads and DOMAIN queries avoid enumerating every guarded subset. See the [33 replay cases](evidence/guarded/encodings.tsv). |
| 🟡 | Infinite functions | Int and Nat constructors with captured expressions, symbolic reads, ordered updates, domain tests, structured results, nested extensional equality and Int/Nat function-space membership. Quantified nesting is limited to 16. No arbitrary infinite sets or portable infinite ITF values. |
| 🟢 | Inductive bounds | A narrow rule proves a lower bound over a fixed map by checking the initial constructor and proving preservation for every branch with SMT. A successful pinned path separately witnesses reachability. Removing the overdraft guard produces a real violation on both checkers. |
| 🟡 | Solver backends | Native Z3 via five C calls and incremental SMT-LIB. Z3 WASM in the browser. Native cvc5 subprocess for selected scalar tasks. No JVM checker fallback. |
| 🟡 | Bounded safety | State and action invariants, some trace invariants, multiple errors, projected views, simulation and partial deadlock detection. Sample-only failure is inconclusive. The default check without a property can establish a path without establishing deadlock freedom. |
| 🟡 | Temporal | Finite lassos, always, eventually, selected action and temporal combinations. Weak and strong fairness for scalar programs and structured updates with dependent assignments, projected subscripts and separate existential enabledness checks. Scalar and arena lasso traces report the loop start. ENABLED can quantify Int and Bool successors for relational predicates. Selected SPECIFICATION configurations include stuttering. General successor constraints and general enabledness remain open. |
| 🟡 | Counterexamples | ITF, multiple numbered files and constrained TLA+ replay. Noncanonical model choices and lasso lengths differ. An empty initial frontier is diagnosed without a fabricated trace (1839). Infinite functions use private trace tags. Concrete arithmetic expressions and constant overrides can be replayed. |
| 🟡 | JSON / CLI control | ADR-005 subset for input and export. Some expression tags and source locations are placeholders. JSON view, max-error, output paths, profiling and smt.randomSeed, selected CLI tuning flags, output directories, seeds, profiling counters and SMT timeout. Simulation pins solver choices without a uniform sampling guarantee. |
| 🟢 | Editor | Local WASM, IBM Carbon, light/dark/system, syntax highlighting for Apalache comments, read-only generated TLA+, line numbers, keyboard controls, drafts, compressed Share links, clipboard fallback, offline cache, downloads, JSON and trace view. 11 lessons × 2 languages × 2 engines in Chromium. |
| 🟡 | Quint | Official parser and analyzer, Blood translation to typed TLA+, state predicates and always/eventually. One self-contained module. No arbitrary module graphs or full Quint language support. |
| 🟡 | Formatting and tooling | CLI fmt with annotation preservation checks, highlight, ir and replay. Formatting coverage and transformed TLA+ output differ. Web editing uses CodeMirror. |
| 🔴 | Exact parity | InfDomFun has one semantic disagreement. Both formerly timed-out sorted postconditions now return bounded passes in Ridge. Apalache timed out. |
| 🟡 | [RPC](rpc/README.md) | Five Shai unary endpoints, JSON-RPC Explorer snapshots and selected paths. Synchronous, loopback only. Replay-based exploration, scalar restrictions and incomplete protocol parity. |
| 🟡 | Native bundles | Linux x86-64, Linux ARM64 and Apple silicon. Single-file installation with first-run extraction. Includes native solvers, parser and RPC server. |
| 🔴 | Full distribution | One-step test covers scalar postconditions and deadlocks. State-level ITF tracee preserves loop indices and evaluates typed enabledness. VMT transpile remains scalar. Config only supports statistics off. Full command parity remains open. Missing full tuning dictionary, output directory contract, diagnostics, complete encodings and full CLI help. |
| 🔴 | Production validation | Need broader differential checks, exact type and trace validation, large models, clean-machine checks, resource isolation, failure injection, release signing and long-running stability tests. |

## Development sequence

1. Preserve the upstream fixtures and status manifests, pin compiler and checker versions, verify case IDs, and keep disagreements visible. Classify timeout, rejection, safety, violation and crash separately. A sample is never a proof of absence.
2. Check traces before optimizing. Compare deterministic state values, validate nondeterministic edges against Init and Next, verify loop closure, and validate init failures separately. Compare type signatures including rows and type variables.
3. Extend the symbolic arena for guarded nested sets, map domains, aliasing and extensional equality. Separate partial-operator semantics from solver choices. Add proof obligations for every optimization and mutate guards as negative controls.
4. Extend temporal, simulation, RPC and configuration coverage, preserving support for source-to-source and JSON consumers. Run each new release against upstream and downstream models in clean workspaces.
5. Benchmark only after semantic validation. Separate cold CLI, warm worker and solver-only costs. Measure p50, p95, peak RSS, timeout rate, parse/encode/solve time and SMT size. Test shared IR and incremental contexts across bounds, selective membership encodings and compositional range proofs. Reject a speedup if it loses a witness or weakens a proof.

## Reference trees

The full setup installs the Apalache source under tools/reference, sTLA+ under tools/stla-src, and their versions in SETUP.md. The TLA+ helper modules under modules/ include Apalache's rewired standard library. See the accompanying license and attribution.
