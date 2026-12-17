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
- Models: source compiled against the library and hand-authored models, with clauses over model types, variants and record values, imported dimensions and units, and refusals for malformed package selections and dangling model references. FR-470's corrected `language: filament` domain-carried clauses and FR-154's valid Text-payload variant are represented by staged cases with their current v0.3.1 refusals.

Most model cases use the [library model](../library/model/library.semantic-ir.json). The hand-authored [QSL-2755 models](model) add imported dimensions and units, rich variant names, record values, and different root units. The FR-470 model uses the corrected `filament` clause language; v0.3.1 still refuses its namespace-member schema before binding. The payload case uses a resolving Text payload and matching source constructor; v0.3.1 still lacks the payload's type-environment representation. The JavaScript model generator remains intentionally limited to its existing simple declarations.

The source files carry requirement references. [example.toml](example.toml) lists each case and its expected exit code. [rules](rules) contains the submitted source, [requests](requests) the compile requests, and [expected](expected) the recorded outcomes.

## Not covered here

- FR-470 AC-1..10 use `qsl-2755-domain-clause-model-admitted` as a staged positive package. Its domain clauses use the required `filament` language; v0.3.1 still refuses the Semantic IR schema because namespace constructs may not carry `members`, before FSL can bind the clauses. The case expects `invalid_model_binding/malformed-declaration` now and exit 0 once intake admits that model shape. TC-954 retains the specific refusal vectors.
- FR-154 model-intake detail is asserted by the running FSpec cases mapped below. The staged payload case has a resolving `Text` payload and matching `Card("card")` source form; v0.3.1 returns `unknown_required_feature` because no type-environment row represents that payload case. FR-154-AC-5 (normalization budget) and AC-47 (supplied runtime values) are accounted for by areas 6/7, and AC-38 is withdrawn. The current FR-154 has no AC-15 row; the nearby reference in AC-13 is to FR-208-AC-15.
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
- FR-154-AC-1: TC-234 I01 (artifact extraction/lift, model root identity, declaration count, keys and origins)
- FR-154-AC-2: TC-234 I02; model-not-supplied-refused, model-wrong-identity-refused (package-selection outcomes)
- FR-154-AC-3: TC-234 I03; qsl-2755-dangling-model-reference-refused (dangling type reference, `missing-name`)
- FR-154-AC-4: TC-234 I07 (version is ignored; declaration keys and effective views remain equal)
- FR-154-AC-6: TC-234 I04 (retitle preserves keys; artifact id changes only its type/member keys)
- FR-154-AC-7: TC-234 I08 (unknown kind/meaning refuses with node identity and origin)
- FR-154-AC-8: TC-234 I09 (valid/invalid artifact ids and the `FR-204` distinction)
- FR-154-AC-9: TC-280 `tc_280_the_document_carries_fr_095_identity_forms` (type, field, operation, parameter and global relationship identities)
- FR-154-AC-10: TC-280 `relationship_document_cases` and declaration-origin cases (malformation order, end refs, duplicate ids and multiplicity)
- FR-154-AC-11: TC-235 variant-type cases and TC-939 typed field/parameter/result cases; qsl-2755-variant-model-aliases-admitted and qsl-2755-payload-variant-staged (valid Text payload form; current type-environment refusal: `unknown_required_feature`)
- FR-154-AC-12: TC-235 M30-M32 (clause, state, transition and step identity forms, wrong owners and collisions)
- FR-154-AC-13: TC-234 I25/I27 and TC-235 M33/M34 (tuple/variant identity collision, field/operation/parameter collision suppression and distinct-owner identities)
- FR-154-AC-14: TC-280 `parameter_name_cases` (invalid names/identity, repeated identities and suppression order)
- FR-154-AC-16: TC-280 `tc_280_an_operation_redefines_only_through_operation_redefines`
- FR-154-AC-17: TC-234 I11/I12 (supported native and unit references; invalid field, parameter and result references)
- FR-154-AC-18: TC-234 I13 (admitted plain Clock field and ordered refusal checks for prohibited Clock members)
- FR-154-AC-19: TC-234 I14 (dimension/unit identities, declaration counts, roots, targets and malformed definitions)
- FR-154-AC-20: TC-235 M35 (field, operation and parameter identities; absent, invalid and mismatched names)
- FR-154-AC-21: TC-234 I15 (Bytes, Duration and JsonObject fields, parameter and result native types)
- FR-154-AC-22: TC-234 I16 (case-sensitive supported native names and malformed native references)
- FR-154-AC-23: TC-234 I18 (Clock parameter, result, alias target and alias-typed field)
- FR-154-AC-24: TC-234 I19 (unit references as field, parameter, result, alias, sequence item and map value)
- FR-154-AC-25: TC-234 I20 (resolved, missing and unsupported union payloads); TC-235 M24-M29; TC-1361 CP-01..CP-08 (payload/clock interactions)
- FR-154-AC-26: TC-234 I21 (Clock field multiplicities produce sequence, set, bag and ordered-set forms)
- FR-154-AC-27: TC-234 I21 (Clock sequence/map item and alias forms)
- FR-154-AC-28: TC-234 I22 (unit-bound initial values, absent optional value and operation update)
- FR-154-AC-29: TC-234 I23 (malformed unit-bound operands, inverted bounds and alias/member behavior)
- FR-154-AC-30: TC-234 I10 and TC-945 composed-document extraction cases
- FR-154-AC-31: TC-234 I24 (bounded unit alias across calls, lets, assignments, collections and operators)
- FR-154-AC-32: TC-386 FO-05 (authored field/supertype array order is retained)
- FR-154-AC-33: TC-234 I25 (tuple positions, order, gaps, duplicates and invalid references)
- FR-154-AC-34: model-version-suffix-refused, model-digest-suffix-refused; TC-234 I28
- FR-154-AC-35: model-identity-absent-refused; TC-234 I29
- FR-154-AC-36: TC-234 I30 (model-root identity; no lock, digest or version)
- FR-154-AC-37: model-supplied-twice-refused; TC-234 I31 (duplicate supplied document and missing selection)
- FR-154-AC-39: TC-234 I32 (option types over native, unit, record and alias targets in fields, parameters, results and collections)
- FR-154-AC-40: TC-234 I33 option nesting, alias, Clock, namespace, presence and incompatible-reference cases
- FR-154-AC-41: TC-234 I33 malformed inner forms, extra members and refusal ordering
- FR-154-AC-42: TC-981 RV-01 (bounded/unbounded Rational, aliases and accepted bound encodings)
- FR-154-AC-43: TC-981 RV-02 (individual Rational constraint, appliesTo and operand refusals)
- FR-154-AC-44: TC-981 RV-04 (paired Rational defects report the first criterion-ordered refusal)
- FR-154-AC-45: TC-981 RV-05 (constraints on fields, parameters, aliases and other value types)
- FR-154-AC-46: TC-981 RV-06 (Rational unit acceptance and malformed unit/scalar refusals)
- FR-154-AC-48: TC-234 I35 and package-map-types cases (supported map key/value types and bounded/unbounded forms)
- FR-154-AC-49: TC-234 I36 and package-map-types cases (ineligible keys, malformed members and bound refusals)
- FR-154-AC-50: TC-1481 NT-01..NT-04 (named map type references and refusal of rendered type text)
- FR-154-AC-51: TC-2048 native-target value types and their type-specific refusals
- FR-154-AC-52: TC-2054 required/optional operation parameter presence and invalid optional encodings
- FR-154-AC-53: TC-234 I37 ClockRef reference fields, optional/collection forms and invalid clock-reference/map-key cases
- FR-470-AC-1..10: qsl-2755-domain-clause-model-admitted (staged namespace-owned invariant, operation pre/postconditions, alias resolution, and state-machine guard; current schema refusal is recorded in the case)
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
