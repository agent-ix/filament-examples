# Layer H acceptance input catalog

This is the text-only input catalog for IR-1774. It has no build, proof, or
replay results. The manifest `ir-1774-layer-h-cell-manifest.jsonl` supplies
the authoritative fixtures, exact obligation and broken control, per-tool
cell IDs, and expected settlement.

## Shape source inputs

The shape input is substituted into each rule source template below. For a
shape row, the FSL model function returns its input, the Rust implementation
returns the same input, and the broken implementation changes the exact
manifest positive fixture to its mutated fixture. Equality and cloning are
provided by the concrete carrier type in that row.

| Manifest shape | FSL type and positive → mutated fixture | Rust carrier | Correct / broken function body |
|---|---|---|---|
| `boolean` | `Boolean`; `true → false` | `bool` | `x.clone()` / `if x == true { false } else { x.clone() }` |
| `bounded-integer` | `Int[0, 2]`; `1 → 2` | `i64` | `x` / `if x == 1 { 2 } else { x }` |
| `unbounded-integer` | `Integer`; mathematical `0 → 1` | `i128` | `x` / `if x == 0 { 1 } else { x }` |
| `rational` | `Rational[-10, 10; 1, 100]`; `1/2 → 2/3` | `Rational` (exact numerator/denominator pair) | `x.clone()` / `if x == GOOD { BAD } else { x.clone() }` |
| `decimal` | `Decimal[0, 10; 2, 2; exact]`; `1.00 → 1.01` | `Decimal` (coefficient and scale) | `x` / `if x == GOOD { BAD } else { x }` |
| `float` | `Float64[nearest-even]`; `1.0f64 → nextafter(1.0f64,+∞)` | `f64` | `x` / `if x == 1.0 { f64::from_bits(1.0f64.to_bits()+1) } else { x }` |
| `quantity` | `Quantity<m, Int[0,2]>`; `1 metre → 2 metres` | `Quantity { metres: i64 }` | `x` / `if x.metres == 1 { Quantity { metres: 2 } } else { x }` |
| `text` | `Text[0, 8; unicode-scalars]`; `"A" → "B"` | `String` | `x.clone()` / `if x == "A" { "B".to_owned() } else { x.clone() }` |
| `bytes` | `Bytes`; `[0x00] → [0x01]` | `Vec<u8>` | `x.clone()` / `if x == [0] { vec![1] } else { x.clone() }` |
| `json` | `JsonObject`; `{"n":1} → {"n":2}` | `JsonObject` (tagged recursive enum) | `x.clone()` / mutate only member `n` from `1` to `2` |
| `uuid` | `UUID`; `00000000-0000-0000-0000-000000000001 → 00000000-0000-0000-0000-000000000002` | `[u8; 16]` | `x` / return the exact second UUID for the first UUID input |
| `timestamp` | `Timestamp`; `2026-01-01T00:00:00Z → 2026-01-01T00:00:01Z` | `Timestamp(i64)` | `x` / increment the selected timestamp by one second |
| `clock-reference` | declared clock identity; `clock-A → clock-B` | `ClockRef` enum | `x` / map `ClockRef::A` to `ClockRef::B` |
| `enum` | `enum HValue { VariantA, VariantB }`; `VariantA → VariantB` | `HValue` enum | `x` / map `VariantA` to `VariantB` |
| `option` | `Option<Integer>`; `Some(1) → None` | `Option<i128>` | `x` / `if x == Some(1) { None } else { x }` |
| `record` | `record HValue { value: Integer; peer: Int[0,1]; }`; `{value:1,peer:0} → {value:2,peer:0}` | `HValue { value: i128, peer: i64 }` | `x` / change only `value` from `1` to `2` |
| `tuple` | `(Integer, Boolean)`; `(1,true) → (2,true)` | `(i128, bool)` | `x` / `if x == (1,true) { (2,true) } else { x }` |
| `union` | `union HValue { A(Integer), B(Boolean) }`; `A(1) → B(true)` | `HValue` enum with `A(i128)` and `B(bool)` | `x` / map `A(1)` to `B(true)` |
| `sequence` | `Sequence<Integer>[0, 4]`; `[1] → [2]` | `Vec<i128>` | `x.clone()` / replace singleton `[1]` with `[2]` |
| `set` | `Set<Integer>[0, 4]`; `{1} → {2}` | `BTreeSet<i128>` | `x.clone()` / replace member `1` with `2` |
| `bag` | `Bag<Integer>[0, 4]`; `{1:1} → {1:2}` | `BTreeMap<i128,u32>` | `x.clone()` / increment multiplicity of `1` from `1` to `2` |
| `ordered-set` | `OrderedSet<Integer>[0, 4]`; `[1] → [2]` | `Vec<i128>` with uniqueness invariant | `x.clone()` / replace singleton `[1]` with `[2]` |
| `map` | `Map<Integer,Text>`; `{1:"A"} → {1:"B"}` | `BTreeMap<i128,String>` | `x.clone()` / change key `1` value from `A` to `B` |
| `reference` | `Reference<HObject>`; `ref(object-A) → ref(object-B)` | `ObjectRef(u64)` | `x` / map object identity `A` to `B` |
| `population` | `Population<HObject>`; `{object-A} → {object-B}` | `BTreeSet<ObjectRef>` | `x.clone()` / replace member `A` with `B` |
| `arbitrary-nesting` | `record HOuter { value: Option<Sequence<HInner>>; }`; `{outer:[Some({x:1})]} → {outer:[Some({x:2})]}` | `HOuter { value: Option<Vec<HInner>> }` | `x.clone()` / mutate only leaf `x` from `1` to `2` |

For each shape row, the FSL model source declares its type (the inline
declaration in the table when needed), then declares this object with that
row's concrete `TYPE` substituted:

```fsl
object HModel identity (value, peer) {
  value: TYPE;
  peer: Int[0, 1];
  operation apply(next: TYPE): TYPE modifies self.value;
}
```

The model file is paired with a rule file using the existing two-file form
(`model M = "..."`) from `examples/real-rust-next`. The Rust binding has the
same state and operation shape:

```rust
#[derive(Clone, PartialEq)]
pub struct HModel<T> {
    pub value: T,
    pub peer: i64,
}

impl<T: Clone> HModel<T> {
    pub fn apply(&mut self, next: T) -> T {
        self.value = next.clone();
        next
    }
}
```

Custom Rust carriers in the shape table are these concrete types: `Rational`
is `{ numerator: i64, denominator: u64 }`; `Decimal` is `{ coefficient:
i128, scale: u8 }`; `Quantity` is `{ metres: i64 }`; `JsonObject` is a
`BTreeMap<String, JsonValue>` where `JsonValue` is a recursive enum; `Timestamp`
is a newtype over seconds; `ClockRef` and `HValue` are enums; `ObjectRef` is a
newtype over `u64`; and `HOuter`/`HInner` are records with the fields shown in
the table. `BTreeSet` and `BTreeMap` use their standard Rust ordering for the
set, bag, population, and map carriers.

For every row the complete FSL function is
`function HInput using v(x: TYPE): TYPE pure { x }`. The corresponding Rust
function is `fn h_input(x: T) -> T { BODY }`. The generic body forms are
`fn h_input<T: Clone>(x: T) -> T { x.clone() }` and
`fn h_input_broken<T: Clone + PartialEq>(x: T) -> T { if x == GOOD { BAD.clone() } else { x.clone() } }`;
`GOOD` and `BAD` are the row's literal fixture values. Rows with custom
carriers replace the equality branch with the concrete mutation shown above.
The unbounded-integer Kani cases retain their manifest `BoundReached`
outcome; fairness Verus cells retain their manifest typed refusals. Those
cells are not relabeled as proved.

## Rule source templates

Each of the 26 shape rows is crossed with each of these 17 rule rows. `T` is
the row's FSL type and Rust carrier; `GOOD` and `BAD` are its exact manifest
fixture values. The fixture source pair above is bound into the model and
function in each row. The FSL and Rust rule inputs below are shared templates,
expanded from the H manifest's shape/rule product rather than grouped by
shape family.

| Manifest rule | FSL rule input | Rust implementation input | One broken variant |
|---|---|---|---|
| `value` | `function Value using v(x: T): T pure { x }` | Bind `h_input(GOOD)` and compare its result with the FSL result. | Bind the `h_input_broken` body from the shape row. |
| `definedness` | `function Defined using v(x: T): Integer pure { if x = GOOD then 1 else 1 / 0 }` | Evaluate the expression at `GOOD`, separately recording definedness and truth. | Evaluate the same expression at `BAD`; retain the undefined operand location. |
| `precondition` | `pre InputIsGood using v on M::HModel::apply { self.value = GOOD }` | Call the bound operation only with a state whose value is `GOOD`. | Supply `BAD`, record the violated precondition, and do not invoke the operation. |
| `postcondition` | `post ReturnsInput using v on M::HModel::apply { result = pre(self.value) }` | Bind `apply(x) -> x`, call with `GOOD`, and record result/post-state. | Bind the body that returns `BAD` for `GOOD`. |
| `frame` | Declare `HModel { value: T; peer: Int[0,1]; }`; operation modifies only `value`. | Set `value` and retain `peer=0`. | Mutate `peer` to `1` while retaining the declared footprint. |
| `invariant-initial` | `invariant ValueIsGood using v on M::HModel at current { self.value = GOOD }` | Initialize `State { value: GOOD, peer: 0 }`. | Initialize `value` to `BAD`. |
| `invariant-preserved` | Same `ValueIsGood` invariant, with the selected operation applied to an invariant-satisfying state. | Identity transition preserves `value=GOOD`. | Mutate the next state's value to `BAD`. |
| `state-constraint` | `constraint ValueIsGood using v on M::HModel at current { self.value = GOOD }` | Admit a state only when `value=GOOD`. | Omit the constraint and admit `BAD`. |
| `function-contract` | The `InputIsGood` precondition and `ReturnsInput` postcondition bind to the same `M::HModel::apply`. | Call that exact bound function with `GOOD`; retain input, result, and state. | Mutate the bound function body to return `BAD`. |
| `temporal` | `temporal AlwaysGood using inf over (s: M::HModel) clock "steps" on origin { always holds(s.value = GOOD) }` | Emit a profile trace whose every event carries `GOOD`. | Change one event payload to `BAD` and retain the violating trace. |
| `fairness` | `temporal FairGood using inf over (s: M::HModel) clock "model-steps" on origin { fair weak M::HModel::apply; fair strong M::HModel::apply; always holds(s.value = GOOD) }` | Close the selected weak/strong fairness lasso with the declared granularity. | Keep `apply` enabled at `GOOD` and omit it from the lasso. |
| `state-graph` | Use `possible`, `always possible`, and `unique path` over the selected `M::HModel` state. | Build the graph with a `GOOD` start and target and preserve the selected path obligation. | Add the reachable `BAD` trap or a second distinct path for that obligation. |
| `two-run` | `function SameResult using v(a: T, b: T): Boolean pure { a = b }` | Run two independent calls from their own admitted state and evaluate the relation. | Change only the second execution to return `BAD`. |
| `step-relation` | Bind the selected operation's pre/post state and require `self.value = pre(self.value)`. | Execute one identity transition and retain the full prior/next tuple. | Change next `value` to `BAD`. |
| `timing` | `temporal OnTime using t over (s: M::HModel) clock "plant-ms" on origin { always[0,1] holds(s.value = GOOD) }` | Emit events with unchanged payload at ticks `0` and `1`. | Change the observed second tick to `2`, retaining clock and interval identity. |
| `protocol` | Use a finite-global protocol over the model state with `Pending` then `Authorized`, carrying `T` as token payload. | Bind the role transition to `authorize`, preserving peer state and returning `Token { payload: GOOD }`. | Return a token with payload `BAD` while retaining the same role transition. |
| `refinement` | Bind concrete and abstract `HModel` operations with the identity mapping and one declared step. | Execute the concrete step and compare it with the abstract step from the same initial mapping. | Change only the concrete next value to `BAD`. |

The acceptance expansion is the Cartesian product of these shape and rule
rows. For each pair, use the matching manifest record's three cell ids
`H/<shape>/<rule>/Kani`, `H/<shape>/<rule>/Verus`, and
`H/<shape>/<rule>/Lean`, plus that record's exact correct/broken expected
results. This yields all 442 shape/rule inputs and 1,326 tool cells. The
source pairs support each pair that has a `Proved` correct case or a `Refuted`
broken case; other expected outcomes remain visible and are not promoted.
Model cells remain Lean checked-import claims; Rust implementations and their
mutants remain Kani/Verus code claims. Multi-step and monitor cells retain the
Layer E `Falsified`/`BoundReached` boundary.

This file is an input design, not evidence that the current released CLI can
run every shape/rule route. No result, build, or measurement is claimed.
