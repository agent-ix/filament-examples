# Cloud bills

A cluster serves two hours of demand: 60 units, then 160. Each replica serves 50 units and costs $0.10 per hour. Capacity must cover demand with twenty percent headroom, with at least two replicas.

Install the latest [FSL driver](https://docs.agent-ix.ai/fsl/guides/set-up-your-environment/) and clone this repository. From the repository root, run:

```sh
make tutorial-cloud-bills-test FSL=/absolute/path/to/fsl
```

The [model description](../../tools/models/cloud-bills.mjs) generates [the model](model/cloud.semantic-ir.json). The [rules](rules/capacity.fsl), [snapshots](data/) and [requests](requests/) are runnable source. The objective sums exact decimal costs over two scaling steps. The holding and adverse snapshots check capacity and the replica floor separately.

## Choose a planning policy

The `PeakBuffer` temporal policy requires three replicas during the peak hour while the planner finds the least-cost two-step plan:

```sh
fsl run requests/plan-policy-peak-buffer.json
```

`NoFourReplicas` makes the plan infeasible because the peak requires four replicas. `plan-policy-unknown.json` shows the refusal for a misspelled policy name.

## Use the checked package without the source program

The checked handoff in [requests/scale-handoff](requests/scale-handoff) was compiled from `rules/capacity.fsl`. The package requests omit `program`, so FSL reads the checked package rather than the source file. For example, run, analyze, or plan from that handoff:

```sh
fsl run requests/twice-package.json
fsl analyze requests/analyze-capacity-package.json
fsl run requests/plan-package-peak-buffer.json
```

The paired `*-source.json` requests show the source route for comparison. The package plan has matching passing, infeasible, and unknown-policy refusal cases.

<!-- output: peak -->
<!-- /output -->
