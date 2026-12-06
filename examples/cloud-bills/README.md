# Cloud bills

A cluster serves two hours of demand: 60 units, then 160. Each replica serves 50 units and costs $0.10 per hour. Capacity must cover demand with twenty percent headroom, with at least two replicas.

Install the latest [FSL driver](https://docs.agent-ix.ai/fsl/guides/set-up-your-environment/) and clone this repository. From the repository root, run:

```sh
make tutorial-cloud-bills-test FSL=/absolute/path/to/fsl
```

The [model description](../../tools/models/cloud-bills.mjs) generates [the model](model/cloud.semantic-ir.json). The [rules](rules/capacity.fsl), [snapshots](data/) and [requests](requests/) are runnable source. The objective sums exact decimal costs over two scaling steps. The holding and adverse snapshots check capacity and the replica floor separately.

<!-- output: peak -->
<!-- /output -->
