# Language values

Language values is a set of small programs over FSL value types: bags, sequences, ordered sets, text, UUIDs, timestamps, floating-point special values and conversions between collections. Each case runs one program and records its result or the refusal it causes.

Install the latest [FSL driver](https://docs.agent-ix.ai/fsl/guides/set-up-your-environment/) and clone this repository. Each case runs one [request](requests/) from this folder. This case checks that bag equality keeps duplicates:

```sh
fsl run requests/bag-multiplicity.json
```

```
run: success (exit 0) at stage execution
result: completed {"value":{"type":"boolean","value":true}}
```

The [rules](rules/) hold the programs and [example.toml](example.toml) states what each case shows. A refused case, such as ordering two UUIDs, exits 20 with the diagnostic recorded in [expected](expected/).

<!-- output: uuid-ordering-refused -->
```
exit 20
refusal: ill_typed: ill_typed (operator-ineligible)
```
<!-- /output -->
