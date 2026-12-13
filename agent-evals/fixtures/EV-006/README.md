---
title: Model a protocol and repair its deadlock
type: how-to
---

EV-006 asks the agent to model Fill from English, analyze the deadlock, and
repair the protocol using either the intended terminal state or a corrected
precondition. The grader runs `fsl analyze` against the agent's own baseline and
repaired source and compares the saved outcomes with those independent runs.
It checks the deadlock's structured prefix, both blocked thread paths and
causes, and the repaired certified exhaustive proof without requiring
reference identifiers. It structurally compares the two parsed sources so the
repair preserves both branches and changes only an intended terminal member
or the blocked branch's precondition predicate. The blocked branch is
identified from the precondition clause in the trusted counterexample,
independent of source branch order. The protocol terminal member follows the
role declarations and precedes the run.

The grader evaluates the changed terminal or precondition predicate with the
public `fsl run` command for every cell value in the bounded `0..3` domain. The
predicate must be false for at least one value, and it must hold at the cell
value recorded in the trusted deadlock state. This rejects semantic tautologies
such as `self.v = self.v` as well as literal `true` predicates.

The grader parses sources with the `fsl-cst` and `fsl-foundation` crates at the
revision pinned in `agent-evals/Cargo.toml`. If that parser refuses source
accepted by the trusted CLI, grading reports `cli-gap:`.

The `reference/` folder holds stored CLI outcomes for the offline stub tests;
grading uses fresh trusted CLI results. In `deadlock-outcome.json` the baseline
analysis exits 10 with the `Main/Both` fork, the `Main/Both/left/A` attempt,
the `TwoPre` block at `Main/Both/right/B` and the join wait. In
`repaired-outcome.json` (intended terminal) and `precondition-outcome.json`
(`TwoPre` precondition) the repair exits 0 with a certified exhaustive proof.

`reference/predicate-run-true.json` is a captured `fsl run --format json`
output in which `probeValue = probeValue` and `not ( probeValue < 0 )` are
`true` at every value from 0 through 3. The grader test replays it. A refusal
while evaluating the generated predicate probe is a grader `harness-error:`,
because the trusted analysis has already accepted the agent's source.

Tool execution failures and timeouts use the `harness-error:` class. An
unsupported protocol analysis route is a `cli-gap:` result. Neither is counted
as an agent artifact failure.
