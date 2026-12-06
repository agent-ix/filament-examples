# Rover

The rover is an example of a delivery vehicle that drives on a lidar and three range sensors whose readings are voted two out of three. Without its lidar it slows down and must stop. In failsafe mode it stays still. Its control loop is a periodic task set.

You can check the mode rules as invariants over a snapshot, call the voting function directly, and check the safe-stop rule over a trace of control steps. A violation of the trace rule comes back with a counterexample.

## The model

- `Rover` has a mode (driving, degraded, safe stop or failsafe), a speed and a stopped flag. It also has a lidar flag, three range readings, a clock in ms and a flag for a wrong vote.
- Its operations give the mode a shape. `loseLidar` takes a driving rover to degraded mode and slows it. `brake` takes a degraded rover to safe-stop mode. `halt` stops a rover in safe-stop mode. `enterFailsafe` takes a stopped rover to failsafe mode, where it stays. `sample` reads the three sensors in every mode but failsafe. Statements about the mode machine start from a driving rover with a working lidar that has not stopped.
- A second model, `rover-spec`, declares a `Vehicle` that can be stopped. It is used by the refinement example.

The models are in [model](model). The preconditions and postconditions of the operations are in [rules/model-checking/mode-machine.fsl](rules/model-checking/mode-machine.fsl).

## Rules

The rules in [rules/modes.fsl](rules/modes.fsl) check one snapshot of the rover. The rule `SafeStopWithin3Steps` is in [rules/safe-stop-steps.fsl](rules/safe-stop-steps.fsl) and checks a trace. The table lists each rule with its requirement and a passing and a failing case.

| Rule | Requirement | Passing | Failing |
| --- | --- | --- | --- |
| `FailsafeIsStill` | In failsafe mode the rover is stopped | `failsafe-still` | `failsafe-rolling` |
| `DegradedIsSlow` | Without lidar the speed is 300 mm/s or less | `degraded-slow` | `degraded-fast` |
| `ObstacleSlows` | With two of three sensors near an obstacle, crawl | `obstacle-crawl` | `obstacle-fast` |
| `SafeStopWithin3Steps` | After losing lidar, stopped within three steps | `safe-stop-in-time` | `safe-stop-late` |
| `SafeStopWithin200msModelTime` | After losing lidar, stopped within 200 ms of model time | `safe-stop-200ms` | `safe-stop-late-200ms` |

The case `obstacle-outvoted` has one sensor reading near and two reading far. The vote outvotes the one sensor, and the rover may drive at normal speed.

## The voting function

The function `twoOfThree` returns true when at least two of its three arguments are true. The case `vote-two-of-three` calls it with the values 1, 1 and 0 and gets true. The case `vote-one-of-three` calls it with 1, 0 and 0 and gets false. A call passes a Boolean as 1 for true or 0 for false.

## The control loop

[rules/control-loop.fsl](rules/control-loop.fsl) declares sensor fusion every 10 ms, the stop monitor every 20 ms and path planning every 50 ms. The case `control-loop-compiles` checks the declaration and exits 0.

## Run a passing and a failing case

From this folder, with `FSL` set to the driver, check the rule over a trace that stops in time:

```
$FSL run requests/safe-stop-in-time.json --format json
```

The recorded result is:

<!-- output: safe-stop-in-time -->
```
exit 0
{"axes":{"activation":"active","execution":"completed","settlement":"closed-scope","truth":"true"},"category":"success","clause":"SafeStopWithin3Steps","result":"tested"}
```
<!-- /output -->

In `safe-stop-late` the lidar is lost at the second step and the rover stops four steps later:

```
$FSL run requests/safe-stop-late.json --format json
```

The recorded result is below. The full counterexample, with the trace prefix, the loop and the decisive position, is in the recorded file.

<!-- output: safe-stop-late -->
```
exit 10
{"axes":{"activation":"active","execution":"completed","settlement":"closed-scope","truth":"false"},"category":"violation","clause":"SafeStopWithin3Steps","position":0,"result":"refuted","counterexample":"recorded in expected/safe-stop-late.json"}
```
<!-- /output -->

## More rules over the trace

These cases back the time pages of the FSL docs.

- `recording-cut-short`, `recording-in-time` and `recording-late` check `SafeStopWithin3Steps` over recordings with no loop. The first two are pending: the recording ends before the rule is decided. The third is violated, because positions 1 to 4 are recorded and none is stopped.
- `safe-stop-late-without-always` checks the rule written without `always`, in [rules/safe-stop-without-always.fsl](rules/safe-stop-without-always.fsl). It is read only at the first state, where the lidar works, so it holds even on the late run.
- [rules/time-operators.fsl](rules/time-operators.fsl) holds one rule per temporal operator and interval form, each checked over the in-time trace (`op-*`), and `StopAfterLoss`, read at every position where the lidar is lost (`stop-after-loss-in-time`, `stop-after-loss-late`).
- `never-stops` checks `EventuallyStopped` over a lasso whose loop is a driving state. The rover never stops, so the rule is violated, and the counterexample is the lasso.
- `in-time-small-budget` gives the check a work budget of 5 units and stops incomplete.
- `keeps-sampling` has a fairness constraint. A recorded trace does not say when `sample` was enabled, so the check is unsupported.
- `timed-safe-stop-compiles` compiles the model-time rule in [rules/timed-safe-stop.fsl](rules/timed-safe-stop.fsl). `safe-stop-200ms` runs it on a timed lasso: lidar loss is at 50 ms and the rover stops at 250 ms, exactly 200 ms later. `safe-stop-late-200ms` uses a separately authored trace with different sensor readings; it stops at 300 ms, 250 ms after lidar loss, and is refuted. Both traces loop on the stopped state so the whole timed rule settles.

The existing `safe-stop-in-time` and `safe-stop-late` cases measure control steps. The two 200 ms cases use the explicit `model-time` clock from the rule file, whose rover `sample` tick is 50 ms. From the repository root, run the real driver and check for recorded-output drift with:

```sh
(cd examples/rover && fsl run requests/safe-stop-200ms.json --format json)
(cd examples/rover && fsl run requests/safe-stop-late-200ms.json --format json)
FSL="$(command -v fsl)" cargo run --quiet --locked --manifest-path tools/fsl-examples/Cargo.toml -- check rover --case safe-stop-200ms --case safe-stop-late-200ms
```

The recorded run used `fsl` 0.2.0, reporting FSL revision `b9b95d3e4999b68859cd81345065fb49a43b9537`; the driver source was filament-driver commit `fd90460f86c51f113cb1e74f71bbeff47853c361`, built with Rust 1.100.0. Its results are checked from `expected/safe-stop-200ms.json` and `expected/safe-stop-late-200ms.json` by the last command.

`safe-stop-200ms` holds:

<!-- output: safe-stop-200ms -->
```
exit 0
{"axes":{"activation":"active","execution":"completed","settlement":"closed-scope","truth":"true"},"category":"success","clause":"SafeStopWithin200msModelTime","result":"tested"}
```
<!-- /output -->

`safe-stop-late-200ms` is violated:

<!-- output: safe-stop-late-200ms -->
```
exit 10
{"axes":{"activation":"active","execution":"completed","settlement":"closed-scope","truth":"false"},"category":"violation","clause":"SafeStopWithin200msModelTime","position":0,"result":"refuted","counterexample":"recorded in expected/safe-stop-late-200ms.json"}
```
<!-- /output -->

## The mode machine

[rules/model-checking/mode-machine.fsl](rules/model-checking/mode-machine.fsl) holds the rules that give the operations their meaning, and the rules the model-checking pages show.

- `model-subjects-mode-machine` compiles the whole file.
- `model-subjects-lidar-loss-degrades` and `model-subjects-brake-from-degraded` check a postcondition on one call of an operation. `model-subjects-brake-while-driving` checks a precondition and is violated, because a driving rover cannot brake.
- `model-subjects-parked` and `model-subjects-terminal-any` compile a `terminal` declaration.
- `fairness-stops-after-lidar-loss` compiles a rule with two fairness constraints.
- `state-graph-queries-possible`, `state-graph-queries-always-possible` and `state-graph-queries-unique-path` compile the three state-graph queries.
- `reductions-constraint` compiles a state constraint.
- `hyperproperties-vote-ignores-lidar` and `hyperproperties-sample-is-deterministic` compile a hyperproperty and a step relation.
- `schedulability-control-loop-mixed` compiles a task set with a high-criticality task and three claims.
- `hybrid-systems-braking` and `hybrid-systems-claim` compile a hybrid model and a claim over it.
- `refinement-controller` compiles the refinement of the rover controller. Halting is the abstract stop.

## Staged

These cases are staged until the language supports them.

- `staged-stops-in-four-events`: Stopped within four recorded events. Needs clock selection.
- `staged-stops-in-four-samples`: Stopped within four fixed-rate samples. Needs clock selection.
- `staged-control-loop-schedulable`: The task set fits and the monitor responds in 10 ms. Needs schedulability analysis in the `analyze` command.
- `staged-vote-probability` and `staged-vote-probability-missed`: The vote is rarely wrong, and a stricter bound that the vote misses. Needs packaging of random parameters.

The step rule also runs on a live feed: `staged-safe-stop-monitor` watches a feed in which the rover stops in time and stays pending, since a rule that must hold always is never settled by a finite feed, and `safe-stop-monitor-late` watches a feed in which the rover is still driving three steps after the lidar was lost, a violation.

`example.toml` records the exact reason and ticket for each.

## Check a 200 ms deadline and the control tasks

The [control-loop timing tutorial](../../tutorials/control-loop-timing/steps.md) checks one lidar-loss episode using the record model in [safe-stop-ms.fsl](rules/safe-stop-ms.fsl). The `rover-ms` clock role is configured with timestamp unit `ms`. The paired traces differ only in whether the rover is stopped at 200 ms: stopping exactly there holds, while first stopping at 201 ms violates the deadline.

The same readings run through the native incremental monitor. A producer test keeps its input open and waits for the monitor's pending event before sending the rest. This exercises the real CLI stream, using reproducible test inputs.

The existing control task set proves `ControlFp` and `StopMonitorFast`. Increasing only the stop monitor's worst-case execution time from 3 ms to 12 ms refutes both claims. The analysis depends on the declared scheduling assumptions and execution bounds.

From the repository root, run `make tutorial-control-loop-timing-test FSL=/absolute/path/to/fsl`. It checks six recorded cases for drift and runs the exact trace, monitor, scheduling and live-producer assertions. The steps record the tool versions used. [Read the tutorial](https://docs.agent-ix.ai/fsl/learn/control-loop-timing/).
