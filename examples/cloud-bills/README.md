# Cloud bills

A cluster serves two hours of demand: 60 units, then 160. Each replica serves 50 units and costs $0.10 per hour. Capacity must cover demand with twenty percent headroom, with at least two replicas.

Install the latest [FSL driver](https://docs.agent-ix.ai/fsl/guides/set-up-your-environment/) and clone this repository. From the repository root, run:

```sh
make tutorial-cloud-bills-test FSL=/absolute/path/to/fsl
```

The [model description](../../tools/models/cloud-bills.mjs) generates [the model](model/cloud.semantic-ir.json). The [rules](rules/capacity.fsl), [snapshots](data/) and [requests](requests/) are runnable source. The objective sums exact decimal costs over two scaling steps. The holding and adverse snapshots check capacity and the replica floor separately.

## Choose a planning policy

The `PeakBuffer` temporal policy requires three replicas in hour 1, the hour before demand reaches 160 units at hour 2. The planner finds the least-cost two-step plan:

```sh
cd examples/cloud-bills
fsl run requests/plan-policy-peak-buffer.json
```

`NoFourReplicas` makes the plan infeasible because the peak requires four replicas. `plan-policy-unknown.json` shows the refusal for a misspelled policy name.

## Use the checked package without the source program

The checked handoff in [requests/scale-handoff](requests/scale-handoff) was compiled from `rules/capacity.fsl`. The package requests omit `program`. First, from `examples/cloud-bills`, compare the source routes:

```sh
fsl run requests/twice-source.json
fsl analyze requests/analyze-capacity-source.json
fsl run requests/plan-policy-peak-buffer.json
```

Then, in a new shell starting at the repository root, copy the example to a unique scratch folder, remove both copies of the source, and run the package routes:

```sh
scratch_dir=$(mktemp -d)
cp -R examples/cloud-bills "$scratch_dir/cloud-bills"
cd "$scratch_dir/cloud-bills"
rm rules/capacity.fsl
rm requests/scale-handoff/sources/source/rules/capacity.fsl
fsl run requests/twice-package.json
fsl analyze requests/analyze-capacity-package.json
fsl run requests/plan-package-peak-buffer.json
```

The package plan also has matching infeasible and unknown-policy refusal cases.

<!-- output: peak -->
<!-- /output -->
