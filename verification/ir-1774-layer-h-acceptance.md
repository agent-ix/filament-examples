# Layer H acceptance matrix: shapes, rules, tools

**State: specification for the future released-tool acceptance run.** This
document defines the complete matrix and evidence to collect. It does not
claim that the Rust proof route, Kani/Verus CLI, or measured records are
available today. Executable cases and measurements are added after the
lowering and execution layers and a proof-capable build host are available.

Layer H checks the architecture as one product. It does not add per-shape,
per-rule, or per-tool proof routes. A case may use a different fixture, but it
uses the same prepared member encoding, admission, CLI, result, and replay
path as every other cell.

## Matrix construction and completeness

The acceptance inventory is the exhaustive product
`Shape × RuleKind × Tool`. `Shape` is the 26-entry enum in FR-838 and Layer B;
`RuleKind` is its 17-entry enum; `Tool` is `{Kani, Verus, Lean}`. The generated
matrix therefore has 1,326 cells. Every cell is materialized from the three
tables below, with a stable id `H/<shape>/<rule>/<tool>` and these fields:

1. subject authority (`code` or checked-import `model`);
2. the correct case and its expected tool/rule settlement (which is not
   necessarily a `Proved` verdict; see temporal/fairness/state-graph and
   multi-step Kani boundaries below);
3. one single-fault broken case and expected refutation/replay, or the one
   named typed refusal permitted for that cell;
4. the other backend that covers the same meaning when refusal is used; and
5. provenance: requirement, fixture identity, selected shape and rule enum
   variants, tool release/version, bounds, and eventual evidence record.

Generation iterates every variant in all three enums and has exhaustive
matches for each. There is no wildcard/default arm. A new enum variant without
all 51 tool/rule intersections is a generation error. Duplicate ids, omitted
cells, multiple refusal causes, and a refusal without its covering backend are
errors. Every runnable cell has both a correct and a broken case; refusal
cells remain visible in the matrix and do not count as proof coverage.

`S × R` is the case input contract: instantiate the shape fixture in the
selected rule template. `T` then determines the authority and settlement
below. Thus no cell is inferred from a neighboring family, and a fixture can
be replaced only if its new encoding and case preserve the named shape/rule
identity. The implementation will generate the product from the same enum
definitions used by admission, not from a hand-maintained list of examples.

## Shape fixture rows

Every row supplies one well-formed positive value and a minimal mutation that
changes the value or its declared invariant. Rule templates below apply to
each row, including when the shape is nested inside another row.

| Shape enum row | Correct fixture | Broken control |
|---|---|---|
| Boolean | `true` | `false` |
| Bounded integer | interior value in declared inclusive range | one admitted value that violates the rule; also exercise both endpoints |
| Unbounded integer | mathematical integer on each side of the predicate boundary | one opposite-side value; Kani reports only its finite Rust representation, while Verus carries the mathematical integer domain |
| Rational | exact reduced fraction | exact adjacent fraction across the predicate boundary |
| Decimal | exact coefficient and scale | coefficient changed by one unit at the same scale |
| Float | finite representable value with the declared comparison | adjacent representable value that violates the comparison; include signed zero/NaN only when the rule admits them |
| Quantity | exact magnitude plus declared unit | same magnitude in a distinct unit or adjacent magnitude, as the rule distinguishes |
| Text | exact Unicode text including the rule's normalization policy | one differing scalar or normalization form that the rule distinguishes |
| Bytes | exact octet sequence | one octet changed; preserve byte semantics |
| JSON | tagged recursive JSON value | change one tag/value or one nested member; never coerce bytes to JSON |
| UUID | valid UUID with declared canonical identity | one different valid UUID |
| Timestamp | exact timestamp and declared clock basis | adjacent timestamp outside the rule's boundary |
| Clock reference | reference to the declared clock identity | another declared clock identity or a missing binding |
| Enum | each declared variant, including payload where present | another variant/payload outside the accepted predicate |
| Option | `None` and `Some(x)` according to the predicate | swap presence or mutate the `Some` payload |
| Record | all declared fields with the selected field identities | mutate exactly one field; include an unchanged peer field for frame cases |
| Tuple | exact positional values | mutate or swap one position; position remains significant |
| Union | selected tag and its matching payload | change only the tag or use an invalid tag/payload pairing |
| Sequence | ordered elements at empty, singleton, and boundary lengths | reorder or mutate one element when order matters |
| Set | distinct elements with set equality | insert/delete one element or violate uniqueness |
| Bag | element multiplicities, including zero/one/two | increment/decrement one multiplicity |
| Ordered set | unique elements in canonical declared order | duplicate or misorder one element |
| Map | key/value pairs including empty and boundary sizes | mutate one value, remove one key, or introduce duplicate key encoding |
| Reference | target identity and referenced value | change target identity while preserving payload shape |
| Population | population membership and selected object identity | omit, duplicate, or substitute the selected member |
| Arbitrary nesting | recursive composition of the rows above, at least two levels | mutate one leaf while retaining outer tags/positions |

Where a row's broken control is not representable in Rust, the corresponding
code cell is an allowed `no Rust binding` refusal only if the model theorem
cell covers the exact meaning. Otherwise the cell is a recorded gap, not a
passing refusal.

## Rule-kind templates

The rule dimension fixes the correct predicate and its single-fault mutation.
Each shape row is substituted into these templates; the harness retains the
actual selected rule kind and shape in its case id.

| RuleKind enum row | Correct case | Broken case / expected evidence |
|---|---|---|
| Value | bind an actual implementation function, invoke it with the row's exact fixture, and compare its observed return with the FSL evaluator's value for that same input | mutate the bound body to return the row's different value while the FSL evaluator still computes the original value; carry the exact input and both results |
| Definedness | evaluate defined on every admitted input, separately from truth | hit one actual undefined operand/value; carry its locus and values |
| Precondition | actual operation is called only where the complete precondition is defined and true | one execution violates the precondition; report the real call inputs, or undefinedness where that is the claim |
| Postcondition | call the bound body and compare its observed result/post-state with the postcondition | one body mutation breaks the postcondition; replay the call once with captured inputs/result/post-state |
| Frame | preserve every location outside the declared write footprint | mutate one undeclared field; preserve old/new snapshots and field identity |
| Invariant initial | all admitted initial states satisfy the initial invariant | one initial state violates it; distinguish initial failure from preservation |
| Invariant preserved | each selected operation from an invariant-satisfying pre-state preserves it | one operation outcome violates it; replay that operation and the pre/post states |
| State constraint | use only the explicitly selected constraint at its admitted obligation | omit or misuse the constraint in the broken case; demonstrate the excluded state is incorrectly accepted |
| Function and contract | invoke the exact bound function and check its declared pre/post/frame contract | mutate the real function body or binding; exact identity mismatch is a typed refusal, not a different function proof |
| Temporal | advance the named monitor for every observed step under the selected TP profile | provide a finite violating trace; replay the trace. A correct bounded product may settle `BoundReached`, not `Proved` |
| Fairness | close the selected weak/strong fairness lasso using the declared granularity | provide a finite violating lasso and replay it; a nondecisive prefix is `BoundReached`, never a proof of fairness |
| State graph | check `possible`, `always-possible`, or `unique-path` under the stated bound | replay a trap/path-pair/undefined refutation; a positive bounded witness remains candidate evidence with `BoundReached` |
| Two-run | run two independent executions from their own admitted states and evaluate the relation | alter one execution or relation so replayed outcomes refute it; vacuous premise is explicitly inconclusive |
| Step relation | execute each named operation and check the relation over actual results/post-states | change one operation or relation and replay the full counterexample tuple |
| Timing | check the existing logical timing obligation against the FR-252 binding and FR-255 interval semantics | violate a bounded agreement/arithmetic/contract obligation; do not infer physical latency or WCET |
| Protocol | bind each role transition to its actual operation and check precondition/result/frame | break one role-bound operation and replay the role transition; unbound role is typed refusal |
| Refinement | check the concrete transition against the declared abstract step/stutter and initial mapping | break one transition/mapping and replay the finite relation; an observed trace or Lean theorem alone is not code refinement evidence |

## Tool axis and cell settlement

| Tool | Subject authority and correct cell | Broken cell | Typed refusal allowed when |
|---|---|---|---|
| Kani | A released CLI run over the bound Rust function, exact prepared member set, explicit inputs/bound, and actual function effects. Finite exhaustive one-transition operation-contract/two-run/step cells may return `Proved` only when the full finite product is covered. | `Falsified` only with a concrete trace/call record that replays against the retained source snapshot. Temporal, fairness, state-graph, and multi-step monitor products use `Falsified` or `BoundReached`, never `Proved`; a correct bounded case expects `BoundReached`. | `requires-bound` when the caller omitted a required bound; `no Rust binding`; an over-limit result only with measured evidence; or a Kani meaning refusal only when Verus or Lean covers it, or the limitation is recorded. |
| Verus | A released CLI run over the same bound Rust function and prepared binding for universal obligations, induction, loop invariants, unbounded structure, or arithmetic outside Kani's capability. `Proved` only when every obligation discharges. For temporal cells, Verus may prove only preservation of `payload == good`. For state-graph cells, it may prove only that each admitted `payload == good` node has an in-scope `payload == good` successor. These safety obligations do not establish monitor acceptance, progress, target reachability, eventual possibility, unique paths, or graph completeness. | A broken code case must produce a counterexample that replays against the retained source snapshot. A Verus non-discharge without a replayed violation is `Inconclusive`, not a refutation. | `requires-bound` for an operation whose product needs a caller bound; `no Rust binding`; measured over-limit only with receipt; or backend-lacks-meaning only when Kani/Lean covers the meaning, or the missing capability is recorded. Fairness remains a model constraint and has no Verus proof route. |
| Lean | Checked-import theorem over the exported model, with the model theorem, import identity, and proof result retained. It is not a Rust execution proof. | Refute the broken model theorem with a concrete model counterexample and check it against the same exported model/import. It cannot be described as replay on Rust. | For code-only claims, `backend-lacks-meaning` because Lean checks model theorems, with Kani/Verus covering the code claim. Missing/bad export or unchecked import is not a proof and must be refused. |

Every cell combines one shape row, one rule row, and one tool row. For example,
`H/record/frame/Kani` is the record fixture plus the frame template plus the
Kani code settlement. A tool's refusal does not erase either other tool cell.
If a cell cannot name a correct case and a broken case, its reason must be
exactly one of the allowed refusal conditions above and the covering authority
must be present. A measured-limit refusal has no proof credit and carries the
measurement record. No refusal may be inferred from missing infrastructure.

## Materialized cell manifest

`ir-1774-layer-h-cell-manifest.jsonl` contains one record for each of the 442
shape/rule pairs. Each record has separate, fully populated `kani`, `verus`,
and `lean` cell tuples, for 1,326 cells total. `shape` and `rule` are the exact
enum-row names above; each tuple explicitly binds the corresponding
`SF/<shape>` fixture, `RF/<rule>` obligation, its own full cell ID, a correct
case ID, a broken-control ID (or one typed refusal), the expected results, and
the covering authority. The `fixture` object gives that cell's exact positive
and mutated value. The `obligation` object gives the exact predicate/action
and its single-fault control. Finite one-transition Kani operation-contract
controls use FR-838 `Refuted` with source replay; multi-step and monitor
controls use the Layer E `Falsified`/`BoundReached` boundary. The Kani
refinement tuple also does not promote a finite run to a universal refinement
proof. Verus refusals name the specific missing meaning and covering authority.
Lean tuples are explicitly model-only; a Lean result is never used as a
Rust-code proof. No cell relies on
“where applicable”, inherits another shape/rule pair's result, or is silently
omitted. The JSONL is data for the future enum-driven matrix generator; no
generated row claims an executed test or measurement today.

## Cross-layer acceptance cases

These are named fixture groups in the same matrix. They do not create separate
routes or stages.

| Case id | Required correct and broken cases | Matrix use and evidence |
|---|---|---|
| `H/wind-brake` | Exercise the actual threshold at 17, 18, and 19 RPM; the correct comparison engages at 18. Include an off-by-one comparator mutant, decoder/unit boundary, stale tick, and invalid input. | Covers bounded integer, Boolean, record, definedness, pre/post, invariant, function/contract, state, and temporal/state-transition cells that apply. Keep the present `examples/turbine` model tests as model evidence; a future Rust binding is required for Kani/Verus code claims. No physical turbine safety claim. |
| `H/deposit` | Bind `Account::deposit(amount: i64)` with balance `0..=7` and amount `1..=3`; select `balance <= 4` and `new_balance >= old_balance + amount`, and retain the unchanged peer-field frame. Mutate the body to a no-op. | Reuse the deposit fixture contract in the handoff and IR-1671. The selected condition admits exactly 15 balance/amount pairs; the correct finite case must report its actual checks and reached covers, while the no-op must yield one replay against captured source. Include `quoin_measurement::verify::verify` as the qualification/measurement wrapper, not as a substitute for the operation binding. |
| `H/withdrawal` | Bind `Account::withdraw(amount)` with an affordability precondition, check exact debit/result/frame, and use a mutant that changes the amount or skips the debit. Include the insufficient-balance vacuity/refusal control separately from a postcondition proof. | Covers precondition, postcondition, frame, invariant, function/contract, and two-run/step-relation cells where the rule applies; preserve the same shared route as deposit. |
| `H/kani-verus-same-function` | One correct Rust function and one mutated body run through Kani and Verus against the same selected rule and binding. Kani's broken case replays; Verus reports its own universal result for that same source function. | IR-1672. Record whether Kani proof is finite and whether Verus discharges every obligation; do not equate their claims. |
| `H/protocol-authorize` | Enumerate `balance=0..=7`, `amount ∈ {1,2,3}`, `audit ∈ {0,1}` in lexicographic order: 48 admitted calls. Success iff `amount <= balance`, subtract amount, set `Authorized`, return `Some(Token { amount })`; otherwise preserve the full state and return `None`. `audit` never changes. Mutant increments returned token amount. | FR-838-AC-9 measured protocol-role fixture. Later positive Kani run checks all 48; negative control is replayed on pinned Rust source. Record 24 balance/amount pairs, 36 successes, 12 insufficient-balance cases, exact encodings/counts, source/binding, tool/version, result/replay, elapsed seconds, peak bytes. Status remains unmet/planned until those records exist. |
| `H/ring-refinement` | Seven FIFO sequences of length at most two over `{A,B}`, each at both heads: 14 concrete encodings. For each, `enqueue(A)`, `enqueue(B)`, `dequeue`: 42 cases. Full/empty are stutter; successful dequeue clears the vacated slot. Mutant omits wraparound head update for successful dequeue at `head=1`. | FR-838-AC-9 measured refinement fixture. Later Kani positive run covers all 42 and replays the negative mutant. Expected counts: enqueue success 12, enqueue full 16, dequeue success 12, dequeue empty 2. Record source/binding, encodings/counts, tool/version, result/replay, elapsed seconds, peak bytes. Status remains unmet/planned until evidence exists. |
| `H/temporal-profiles` | TP-1 event-position, TP-2 fixed-sample, TP-3 timestamped-event, TP-4 infinite-trace; provide one correct bounded trace and one replayed violating trace per admitted profile. | Use `TemporalTrace` semantics and `fsl-eval::automaton` monitor source. Correct bounded products settle `BoundReached`, not `Proved`; no alternate temporal authority. |
| `H/positive-guards` | Vacuous premise, false-but-defined precondition, undefined precondition operand, empty product, and exhausted bound are each an explicit control. A false-but-defined precondition prevents the call and is inconclusive for the operation claim, never a refutation of precondition definedness. An undefined precondition is evaluated before invocation and may refute the definedness obligation. Mutate one authored condition at a time; replay parity requires a source-retained trace to reproduce the same violation. | IR-269 and FR-838-AC-11. Vacuity/incomplete checking never gets proof credit. The mutation gate must make each changed rule/body produce its expected negative outcome. |
| `H/old-gates` | Restore the former expression/value, model/function/effect, and temporal gates as named rule-template instances, not parallel engines. | IR-1455, IR-1460, IR-1468; exercise the same matrix generator and CLI. |

## Released-tool guide and evidence record

The final example is runnable from a clean machine only when the released FSL
CLI and its sibling launcher advertise the needed Kani/Verus providers. The
guide will use the repository's pinned release install path and invoke the
public command (`fsl prove`) against a checked request. It will not require a
checkout-internal runner, manually generated proof source, or per-example
command grammar. The same prepared request and Rust function binding are used
for the positive and mutated cases. The Kani and Verus records remain separate.

At the future build-host run, retain one record per measured protocol and
refinement fixture with: source commit/hash; crate/function bindings; exact
encodings; admitted input/transition counts; CLI, Kani, and Verus versions as
applicable; proof result; counterexample replay result; wall seconds; peak
bytes including child processes; and whether the record is positive or the
separate negative control. Use the shared per-proof 300-second and
16,000,000,000-byte ceilings. Do not publish placeholders as measured data or
mark FR-838-AC-9 met before both source-bound records exist.

The acceptance table stays in design until the build host can run the released
tools. The expected clean-machine documentation must then show installation,
source binding, command, proof output, broken-body mutation, concrete replay,
and the measured record fields without claiming model evidence is code proof.

## Architecture references

- [Layer B shared shape/rule meanings and FR-838](https://github.com/agent-ix/filament-specification/blob/main/spec/functional/ir-proof/FR-838-define-proof-meaning-for-every-shape-and-rule-kind.md)
- [Layer D prepared member and code binding](https://linear.app/agent-ix/issue/IR-1770)
- [Layer E transition product](https://linear.app/agent-ix/issue/IR-1771)
- Proof architecture (2026-12-27): one prepared route, Kani finite claims, Verus universal obligations, and Lean checked-import model theorems; the handoff and architecture ticket remain the authority for their detailed ownership boundaries.
- [Existing staged linked-function fixtures](../examples/real-rust-next/example.toml)
- [Existing wind threshold model fixture](../examples/turbine/README.md)

These references define meanings and dependencies. Layer H does not copy their
lowering, preparation, monitor, result, or replay mechanisms.
