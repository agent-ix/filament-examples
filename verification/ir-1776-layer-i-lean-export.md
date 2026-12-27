# Layer I: Lean export coverage over the shared Shape

**Status: specification.** This is the pre-code coverage contract for IR-1776.
It records no implementation, proof run, or measurement. Layer I depends on
Layer A for the shared `Shape` and on an available build lane for later
executable acceptance.

## Authority and boundary

Lean checks exported **model theorems** for the 442 shape/rule pairs FR-838
routes to L. The exporter consumes the same exhaustive `Shape` and typed
`RuleKind` definitions as the other layers. It must not define a parallel
value representation, reconstruct shape domains in a Lean-only registry, or
make a claim about Rust execution. Kani and Verus retain their FR-838 code
claim ownership. Existing FSL checked import remains the only Lean evidence
settlement path.

The product is `Shape × RuleKind`: 26 shapes × 17 rules = 442 cells. Each
cell has one exact target over the prepared model, a correct model case, a
single-fault broken case, and a checked result path. Layer H's fixture and
rule-template definitions are reused by identity; its complete fixture
inventory is in
[`ir-1774-layer-h-acceptance.md`](ir-1774-layer-h-acceptance.md) and its
materialized shape/rule records are in
[`ir-1774-layer-h-cell-manifest.jsonl`](ir-1774-layer-h-cell-manifest.jsonl).
Those documents define test inputs, not additional lowering or evidence
routes.

## Coverage matrix

The rule columns are exhaustive and use the FR-838 / Layer B names. Every
`L(P/R/B/I)` entry means that the cell has all four checked model outcomes:
`Proved` for its correct case, `Refuted` for its broken case, `Bounded` for
an incomplete finite search that reaches its declared bound, and
`Inconclusive` when checking cannot decide or cannot establish the reported
extent. No entry means that the Lean outcome is Rust evidence.

| Shape | Value | Definedness | Precondition | Postcondition | Frame | Invariant initial | Invariant preserved | State constraint | Function and contract | Temporal | Fairness | State graph | Two-run | Step relation | Timing | Protocol | Refinement |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| Boolean | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) |
| Bounded integer | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) |
| Unbounded integer | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) |
| Rational | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) |
| Decimal | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) |
| Float | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) |
| Quantity | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) |
| Text | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) |
| Bytes | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) |
| JSON | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) |
| UUID | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) |
| Timestamp | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) |
| Clock reference | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) |
| Enum | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) |
| Option | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) |
| Record | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) |
| Tuple | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) |
| Union | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) |
| Sequence | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) |
| Set | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) |
| Bag | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) |
| Ordered set | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) |
| Map | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) |
| Reference | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) |
| Population | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) |
| Arbitrary nesting | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) | L(P/R/B/I) |

There are no planned per-cell refusals: each listed shape/rule meaning is in
Lean's model-theorem remit. A missing Rust binding is irrelevant to this
model-only route. If a particular request requires a user-supplied bound,
that request may return the existing typed needs-bound refusal until the
bound is supplied; it is not a shape/rule coverage exception. A measured
resource limit may produce the existing over-limit disposition with its
measurement. Neither condition is `Bounded`.

## Requirements

| ID | Requirement |
|---|---|
| I-1 | The exporter shall consume Layer A's shared `Shape` and the shared typed `RuleKind`; it shall have no second shape/value model and no independently derived domain encoding. |
| I-2 | Lowering shall match every shape and rule variant exhaustively. Adding a variant to either shared enum shall fail compilation until its lowering, target, and checked outcome are handled. Wildcard/default handling is prohibited. |
| I-3 | For each of the 442 cells, export shall produce one deterministic target from the prepared member order, exact shape, exact rule, assumptions, and source map. A target's identity shall bind the full FR-299 key, target bytes, ordered records, and all relevant provenance. |
| I-4 | Shape construction shall be compositional for all nested forms in FR-838. Records, tuples, unions, options, collections, maps, references, and populations shall retain their declared tags, positions, equality, identity, bounds, and nesting semantics. A family-specific lowerer, domain derivation, or second request type is not permitted. |
| I-5 | Rule lowering shall preserve FR-838's distinctions. In particular initial and preserved invariants are separate targets; precondition definedness is separate from truth; frame and state constraints retain their selected obligation; function/contract and step relation retain their actual model operation; temporal, fairness, and state-graph rules retain their declared monitor/bound semantics; two-run, timing, protocol, and refinement retain their named relational/transition premises. |
| I-6 | A positive Lean artifact shall be recompiled in confinement against the emitted module and accepted only when the named theorem has exactly the exported target type. Import allowlist, axiom closure, unsafe/sorry checks, Lean and `lean4checker` identity, staged compilation, copied-olean inspection, and exact module boundary shall remain enforced by the existing checked import. |
| I-7 | A `Refuted` result shall require a concrete model witness for the negated exported target. The witness shall be checked against the same emitted model and exact cell identity by the existing FSL settlement path. It is model counterexample evidence; it shall not be called Rust replay or a code refutation. Missing, mismatched, or non-decisive witnesses settle `Inconclusive`. |
| I-8 | A `Bounded` result shall identify the caller's finite bound, exact bounded model target, and checked search extent. It denotes an incomplete finite search that reached its declared bound; it shall never imply complete bounded coverage, an unbounded theorem, or a universal theorem. A limit without a checked report of the searched extent is `Inconclusive`, and a missing required caller bound uses the existing needs-bound refusal. |
| I-9 | `Proved`, `Refuted`, `Bounded`, and `Inconclusive` shall use the existing FSL result vocabulary and single settlement owner. Evidence variants shall remain inside the existing evidence envelope; no new Lean-only result enum, request grammar, exporter, replay path, or result route may be added. |
| I-10 | Every result shall bind the same Shape/rule identity, model/export key, target, conditions, ordered prepared members, mapper/tool versions, trusted assumptions, and checked extent. A stale artifact, changed target bytes, wrong theorem, added axiom, or evidence from a neighboring cell shall be rejected. |
| I-11 | Lean shall claim model semantics only. There is no transfer to Rust code without the separate FR-488 correspondence obligation; Lean's result cannot satisfy a Kani or Verus code cell. |
| I-12 | Each proof shall share one monotonic 300-second and 16,000,000,000-byte budget across preparation, export, checking, and all child work. Caller and parent limits may reduce these ceilings; a per-child reset is not allowed. |

## Acceptance checks for the later build lane

The implementation phase shall generate and enumerate all 442 cell IDs from
the shared enum definitions and show no duplicate or omitted cell. For each
cell it shall exercise a correct target and a one-fault broken target using
the H fixture/template identity. The released path shall demonstrate a
checked positive theorem, checked counterexample witness, checked incomplete
finite search that reaches its declared bound with the exact searched extent,
and a non-decisive case with no checkable extent. Altered target bytes, stale
descriptor, wrong theorem, added axiom, unchecked artifact, and a witness
from another cell shall be rejected. These checks do not claim a Rust run.

## References

- FR-838, shared shape/rule meanings and L route: [FSpec source](https://github.com/agent-ix/filament-specification/blob/main/spec/functional/ir-proof/FR-838-define-proof-meaning-for-every-shape-and-rule-kind.md)
- Layer A: shared Shape and rule definitions (dependency; no duplicate model)
- Layer H: [`ir-1774-layer-h-acceptance.md`](ir-1774-layer-h-acceptance.md) and the JSONL cell manifest linked above
- Architecture: one prepared route, shared shape semantics, checked model import, and no transfer from a Lean model theorem to a Rust code claim without FR-488 correspondence.
