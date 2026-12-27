# Layer H inputs for currently represented shapes

Text-only acceptance inputs for the H manifest. No build, proof, or replay was
run. “Currently represented” means the three shapes fully represented by the
current FSL model lowerer: Boolean, bounded integer, and unbounded integer.

## Shared input sources

The shape substitution below is expanded with each of the 17 manifest rule
rows. The H manifest remains authoritative for rule obligations, broken
controls, and per-tool expected settlements. Each expanded input therefore
binds one source pair to `H/<shape>/<rule>/{Kani,Verus,Lean}`; the same source
pair is used by all three tool cells for that shape/rule.

| Shape | Positive → mutated value | FSL model input | Correct Rust implementation | Broken Rust variant |
|---|---|---|---|---|
| Boolean | `true → false` | `function h_input using v(value: Boolean): Boolean pure { value }` | `pub fn h_input(value: bool) -> bool { value }` | `pub fn h_input_broken(value: bool) -> bool { if value { false } else { value } }` |
| Bounded integer | `1 in Int[0,2] → 2 in Int[0,2]` | `function h_input using v(value: Int[0, 2]): Int[0, 2] pure { value }` | `pub fn h_input(value: i64) -> i64 { value }` | `pub fn h_input_broken(value: i64) -> i64 { if value == 1 { 2 } else { value } }` |
| Unbounded integer | `mathematical integer 0 → 1` | `function h_input using v(value: Integer): Integer pure { value }` | `pub fn h_input(value: i128) -> i128 { value }` | `pub fn h_input_broken(value: i128) -> i128 { if value == 0 { 1 } else { value } }` |

For every row below, substitute that shape's `positive` and `mutated` values
from `ir-1774-layer-h-cell-manifest.jsonl` for the rule template's `good` and
`bad`. The broken implementation changes only the selected positive fixture;
it is the one source mutation supplied to the manifest's broken-control case.
The full H rule obligation and its distinct control are copied in the
manifest, so they are not replaced by this shared return-value function.

## Manifest expansion

The expansion is by manifest row, not by an inferred family. Each listed
shape/rule tuple names three distinct H cells. Its exact expected settlement
and case IDs are read directly from the matching JSONL record. This list
contains 51 source bundles and 153 cell identities.

| Shape | Rule rows expanded from the manifest |
|---|---|
| `boolean` | `value`, `definedness`, `precondition`, `postcondition`, `frame`, `invariant-initial`, `invariant-preserved`, `state-constraint`, `function-contract`, `temporal`, `fairness`, `state-graph`, `two-run`, `step-relation`, `timing`, `protocol`, `refinement` |
| `bounded-integer` | `value`, `definedness`, `precondition`, `postcondition`, `frame`, `invariant-initial`, `invariant-preserved`, `state-constraint`, `function-contract`, `temporal`, `fairness`, `state-graph`, `two-run`, `step-relation`, `timing`, `protocol`, `refinement` |
| `unbounded-integer` | `value`, `definedness`, `precondition`, `postcondition`, `frame`, `invariant-initial`, `invariant-preserved`, `state-constraint`, `function-contract`, `temporal`, `fairness`, `state-graph`, `two-run`, `step-relation`, `timing`, `protocol`, `refinement` |

The corresponding cell IDs are exactly
`H/<shape>/<rule>/Kani`, `H/<shape>/<rule>/Verus`, and
`H/<shape>/<rule>/Lean`. The source of expected results is the `kani`,
`verus`, and `lean` object of each matching manifest record. In particular,
the examples do not relabel the unbounded-integer Kani `BoundReached` cases or
the fairness Verus typed refusals as proofs. Broken-code refutation and
replay expectations also remain per-cell as recorded there.

## Rule-specific binding

Each source bundle is paired with the exact `obligation.correct` and
`obligation.broken` text from the corresponding JSONL row. These are the
concrete selected-shape conditions to bind to the source pair above:

| Rule | Correct and broken input condition |
|---|---|
| `value` | Compare actual `f(x)` with the FSL value for the same `x=good`; mutate the actual result to `bad`. |
| `definedness` | Evaluate `if x == good { 1 } else { 1/0 }`; the control selects `x=bad` and the undefined branch. |
| `precondition` | Evaluate the manifest's defined-true precondition at `good`; control evaluates its undefined branch at `bad` before calling the operation. |
| `postcondition` | Require `result == x` on `good`; control returns `bad` for the same input. |
| `frame` | Put the selected value in `state.value` and retain `peer=0`; control mutates only `peer` despite the declared footprint. |
| `invariant-initial` | Initialize `state.value=good`; control initializes it to `bad`. |
| `invariant-preserved` | Apply identity transition from `state.value=good`; control changes the next value to `bad`. |
| `state-constraint` | Admit only a state with `value=good`; control omits the constraint and admits `bad`. |
| `function-contract` | Call bound `f(x)=x` with `good`; control mutates its body to return `bad`. |
| `temporal` | Carry `good` at each profile event; control changes one event value to `bad` and keeps the violating trace. |
| `fairness` | Carry the selected value in both action states and close a fair lasso; control leaves action `a` enabled at `good` but omits it from the lasso. |
| `state-graph` | Preserve the selected value on start and target nodes; control adds the manifest's trap or second path for the selected state-graph obligation. |
| `two-run` | Run two independent `identity(good)` calls and require equal results; control mutates only lane 2 to return `bad`. |
| `step-relation` | Require `next.value == prior.value` for the selected value; control changes the next value to `bad`. |
| `timing` | Preserve the selected payload at ticks `0 -> 1`; control changes the observed tick to `2`. |
| `protocol` | Preserve the selected payload through the manifest's `Pending` to `Authorized` operation; control returns a token containing `bad`. |
| `refinement` | Map concrete `good` to abstract `good` through identity transition; control changes only the concrete next value to `bad`. |

The obligation text in the manifest supplies the full state, transition,
profile, and binding details for each case. The table above is an index to
those exact rows, not a second rule encoding or result route. This input set
does not claim that today's released CLI can yet run every rule template.
