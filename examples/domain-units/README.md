---
type: reference
---

# Domain model units

A domain model unit is an FSL source file that starts with `domain "<identity>";` and declares the model's types, objects and populations. A rule unit selects it with `model M = "<identity>";`.

`requests/model/orders.fsl` declares an abstract `Order` with an enum, a record and an invariant, and a `WebOrder` that extends it. `requests/model/shipping.fsl` adds redefined and subsetting fields and an operation that `Parcel` redefines, so `self.measure(0)` runs the body of the object's own type.

Run from the repository root:

```sh
cargo run --quiet --locked --manifest-path tools/fsl-examples/Cargo.toml -- check domain-units
```

Set `FSL` to the driver binary. `fsl check` takes a model unit with `--model <identity>=<file>`; a run request lists it in `models` with the format `native-model-unit/1`.
