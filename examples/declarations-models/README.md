---
type: reference
---

# Declarations and models cases

Declarations-models is a corpus for the declaration forms of FSL source and for source that is bound to a model. Each case is a short source file, checked with `fsl check` or compiled against a model with `fsl compile`, and each compares its outcome with a recorded result. A case's statement says what the program declares and what the standard requires of it.

Run the cases from the repository root:

```sh
cargo run --quiet --locked --manifest-path tools/fsl-examples/Cargo.toml -- check declarations-models
```

Set `FSL` to the driver binary. To run a subset, add `--case 'unit-*'`.

The corpus is driven by the FSL standard's declaration and model requirements, not by a list of known defects. Each area has valid cases, invalid cases that name the refusal the standard requires, and boundary cases at the edge of a rule. The areas are:

- Dimensions and units: the unit graph rules of the standard's unit table (one root per dimension, no cycles, no zero scale, targets of one dimension, derived dimensions that need a base unit), the order in which defects are reported, and the coexistence of a unit and a record of one name.
- Profile selection: the header, the unknown language, edition and profile refusals, the declaration forms each layer admits, and the missing selection of a `using` alias.
- Name resolution: duplicate declarations of every kind, missing imports, forward references, alias chains and cycles, and unresolved types.
- Declaration minimums: the smallest enumeration, record, tuple and union, and the refusal of an empty one.
- Object declarations: identity, fields of every type kind, `extends`, populations, operations and their `modifies` frames, and the invariant, precondition and postcondition clauses that bind to them.
- Models: source compiled against the library and hand-authored models, with clauses over model types, variants and record values, imported dimensions and units, and refusals for malformed package selections and dangling model references. FR-470's domain-carried clauses are represented by an explicitly staged model case.

Most model cases use the [library model](../library/model/library.semantic-ir.json). The hand-authored [QSL-2755 models](model) add imported dimensions and units, rich variant names, record values, and different root units. Separate model fixtures preserve the current FR-470 namespace/clauses and payload-bearing variant intake refusals as staged cases. The JavaScript model generator remains intentionally limited to its existing simple declarations.

The source files carry requirement references. [example.toml](example.toml) lists each case and its expected exit code. [rules](rules) contains the submitted source, [requests](requests) the compile requests, and [expected](expected) the recorded outcomes.

## Not covered here

- FR-470 AC-1..10 use `qsl-2755-domain-clause-model-admitted` as a staged positive package: the selected model is currently refused by the Semantic IR schema because namespace constructs may not carry `members`, before FSL can bind the domain clauses. The case expects `invalid_model_binding/malformed-declaration` now and exit 0 once intake admits that model shape. TC-954 retains the specific refusal vectors.
- FR-154 model intake retains its existing AC-2, AC-34, AC-35 and AC-37 cases. `qsl-2755-dangling-model-reference-refused` asserts the AC-3 missing-name refusal. `qsl-2755-payload-variant-staged` records the observed `unknown_required_feature` for a payload-bearing variant and expects a checked package when supported. The full malformed-node, relationship, identity, constraints, option, rational, map, reference, accounting and supplied-value matrices remain in the specification test cases. AC-38 is withdrawn.
- FR-002-AC-1 (an exact import resolves a qualified type name) and FR-002-AC-5 (`foreign_reference`): they need a second package or a foreign authority; QSL-2755.
- The complete quantity result and charge vectors, including TC-187 rows U11m, U11q to U11u, U11x, U11y and U11z1 to U11z3, remain in TC-187. These corpus cases compile representative model-backed expressions and declarations; they do not replace those value-level vectors. FR-141-AC-7/8 and FR-143-AC-6/17 have focused model-backed cases; full identity and mutation comparisons remain in TC-940, TC-942 and TC-188. FR-610 checked-package emission and wire criteria remain in their checked-package tests.
- Accounting criteria (FR-142-AC-7, FR-143-AC-8 and AC-14): evaluator limit vectors.

## Coverage

Each line gives a requirement or acceptance criterion of the FSL specification and the cases that exercise it.

- FR-001: header-unknown-edition-refused, header-unknown-language-refused, header-missing-refused
- FR-001-AC-2: profile-unknown-refused
- FR-001-AC-4: profile-use-site-no-header-refused, profile-use-site-wrong-alias-refused
- FR-001-AC-5: profile-model-complete-admits-functions, profile-temporal-complete-admits-functions, profile-state-graph-function-refused, profile-state-queries-function-refused, profile-state-core-clause-admitted
- FR-001-AC-6: profile-state-core-function-refused, profile-state-queries-predicate-admitted, profile-state-core-predicate-refused, profile-state-queries-function-refused, profile-state-core-filter-refused
- FR-001-AC-8: profile-temporal-complete-admits-functions
- FR-002: declaration-forward-reference-admitted, type-alias-cycle-of-two-refused, type-alias-self-cycle-refused, type-alias-chain-admitted, function-calls-undeclared-function-refused, declaration-unused-admitted, model-invariant-alias-independent, alias-of-collection-admitted, alias-through-record-field-admitted, function-parameter-of-undeclared-record-refused, function-result-of-undeclared-type-refused
- FR-002-AC-2: import-missing-package-refused, model-not-supplied-refused, model-wrong-identity-refused
- FR-002-AC-3: function-duplicate-name-refused, record-duplicate-name-refused, type-duplicate-alias-refused, enum-and-record-duplicate-name-refused, record-duplicate-field-refused, union-duplicate-member-refused, function-duplicate-parameter-refused, object-duplicate-name-refused, model-alias-duplicate-refused
- FR-007: declaration-unused-body-still-checked
- FR-019: header-unknown-edition-refused, header-unknown-language-refused, header-missing-refused
- FR-019-AC-6: object-invariant-bound-anchor-admitted, object-invariant-unknown-field-refused, object-invariant-without-anchor-refused, object-invariant-on-unknown-object-refused, object-pre-post-on-operation-admitted, object-pre-on-unknown-operation-refused, model-invariant-on-model-type-compiles, model-pre-and-post-on-model-operation-compile, model-pre-on-unknown-operation-refused, model-invariant-without-anchor-refused
- FR-020: profile-two-aliases-of-one-definition-admitted
- FR-044: model-range-proof-over-field
- FR-141-AC-2: enum-declared-with-label-admitted
- FR-141-AC-7/8: qsl-2755-variant-model-aliases-admitted (model variant members, including non-identifier names, selected under aliases)
- FR-142-AC-1: unit-valid-graph-admitted
- FR-142-AC-18/19/20/22: qsl-2755-imported-dimensions-admitted (unit by imported dimension, local/imported same-name units, cross-owner composition and equivalence)
- FR-142-AC-21: qsl-2755-dimension-distinct-refused (incompatible imported dimensions without an equivalence)
- FR-142-AC-23/25: qsl-2755-equivalent-conversion-admitted (equivalent-unit conversion type and non-affine unary minus type)
- FR-142-AC-24: qsl-2755-equivalence-no-root-refused (equivalence cannot refer to a missing root unit)
- FR-142-AC-26: qsl-2755-different-root-conversion-admitted (equivalent dimensions with different package root units)
- FR-142-AC-13: unit-and-record-of-one-name-coexist, unit-duplicate-name-refused
- FR-142-AC-15: unit-zero-scale-refused, unit-two-roots-refused, unit-cycle-of-two-refused, unit-cycle-reversed-source-order, unit-self-cycle-refused, unit-target-missing-refused, unit-target-other-dimension-refused, unit-zero-scale-on-missing-target, unit-earliest-unit-checked-first, unit-two-roots-before-self-cycle, unit-first-dimension-refused-second-not-examined
- FR-142-AC-16: unit-derived-dimension-without-base-unit-refused, unit-derived-product-dimension-without-base-unit-refused, unit-derived-fourth-power-without-base-unit-refused, unit-dimensionless-derived-dimension-admitted, unit-derived-dimension-with-base-unit-admitted
- FR-142-AC-17: dimension-cycle-of-two-refused, dimension-self-cycle-refused, dimension-unknown-term-refused, dimension-unknown-term-before-cycle
- FR-143-AC-6/17: qsl-2755-record-value-aliases-admitted (record value identity selected under two aliases and compared)
- FR-143-AC-9: model-record-typed-function-parameter, model-reference-of-other-type-refused
- FR-143-AC-12: union-duplicate-member-refused
- FR-144-AC-9: alias-of-collection-admitted
- FR-146-AC-7: function-nonrecursive-needs-no-measure, function-call-to-record-refused
- FR-146-AC-10: union-single-member-admitted
- FR-149: model-field-wrong-type-comparison-refused
- FR-154-AC-2: model-invariant-on-model-type-compiles
- FR-154-AC-3: qsl-2755-dangling-model-reference-refused (unresolved model field type)
- FR-154-AC-11: qsl-2755-payload-variant-staged (payload-bearing model variant; current observed refusal is `unknown_required_feature`)
- FR-470-AC-1..10: qsl-2755-domain-clause-model-admitted (staged namespace-owned invariant, operation pre/postconditions, alias resolution, and state-machine guard; current schema refusal is recorded in the case)
- FR-154-AC-34: model-version-suffix-refused, model-digest-suffix-refused
- FR-154-AC-35: model-identity-absent-refused
- FR-154-AC-37: model-supplied-twice-refused
- FR-339: enum-empty-refused, tuple-empty-refused, record-empty-refused, model-clause-header-in-clause-refused, enum-single-member-admitted, record-single-field-admitted, tuple-single-component-admitted, union-single-member-admitted
- FR-480-AC-1: model-reference-literal-unquoted-refused
- FR-480-AC-2: model-reference-literal-types-as-reference, model-reference-literal-unknown-type-refused
- FR-480-AC-6: model-reference-literal-space-before-hash-refused, model-reference-literal-chained-refused
- FR-610-AC-1: object-declaration-with-members-admitted, object-extends-admitted, object-identity-unknown-field-refused, object-duplicate-field-refused
- FR-610-AC-2: model-and-source-type-of-one-name-differ
- FR-610-AC-3: object-identity-unknown-field-refused
- FR-610-AC-5: object-field-of-record-type-admitted, object-field-of-enum-and-option-type-admitted
- FR-610-AC-6: object-field-population-type-refused, object-field-of-unknown-type-refused, object-field-of-function-name-refused
- FR-610-AC-8: object-operation-modifies-unknown-field-refused
