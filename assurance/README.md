# Assurance example

The assurance example is a small shop service whose refund rule is written as requirements, tested, and backed by recorded evidence. It is the example of the Assurance guides on the docs site.

You can check the requirements, read the test matrix, record test runs and a reviewed change, and record a measurement with `quire` and `quoin`.

## Contents

- [project](project): the repository the steps start from.
  - `spec/stakeholder/StR-001-refunds-never-overpay.md`: the stakeholder requirement.
  - `spec/functional/FR-001-refund-limit.md`: the functional requirement and its two acceptance criteria.
  - `spec/design/ADR-001-check-refund-before-paying.md`: the decision record that realizes `FR-001`, so the matrix has a design element for it.
  - `spec/evidence/suites.md`: the test suite the evidence names.
  - `spec/assurance/MP-001-refund-test-pass-rate.md`: a measurement plan.
  - `src/refund.mjs` and `tests/refund.test.ts`: the code and the test of the first criterion. `fixtures/refund-refused.ts` is the test of the second criterion, which a step copies into `tests/`; `fixtures/refund-broken.mjs` is a change that breaks the rule.
  - `tools/junit-trace.mjs`: adds the criterion ids each test is tagged with to the JUnit report of `node --test`, as a `<property name="trace">` per test case, which `quoin evidence record --adapter junit` reads. Node's own JUnit reporter does not write it.
  - `results/`: empty; the steps write the test reports here.
  - `change/`: the change record, the proof attestation, the review decision and the audit report of the change steps. They are written by hand in the forms `quoin` reads. Values such as the tool version, the operating system, `base_revision: main` and `candidate_revision: candidate-1` are illustrative.
  - `measurements/collection.json`: one measurement against the plan.
- [steps.md](steps.md): every command, in order.
- [expected](expected): the recorded output of each step.

## Usage

Run every step on a fresh copy of the project and compare the output with the recorded output:

```
make assurance-test
```

The run needs Node.js 22.18 or later, npm, git, and network access to npmjs.org and github.com. It installs `quire`, `quoin` and the spec modules into a new temporary home folder. Record the outputs again with `make assurance-record`.

## Go

[go-project](go-project) is the same refund rule in Go: `refund.go` names the criteria it implements with `//ix:implements`, and `refund_test.go` the ones its tests verify with `ixtrace.Verifies`. `testdata/refund_broken.go` is a change that breaks the rule.

[go-steps.md](go-steps.md) validates the requirements, runs the tests through [ix-trace-go](https://github.com/agent-ix/ix-trace-go), records a failing run that binds nothing and then a passing run that binds both criteria. Run the steps with `make go-assurance-test`, which compares them with [go-expected](go-expected), and record the outputs with `make go-assurance-record`. They also need Go 1.25 or later.
