# Cold-chain fulfillment

A cold-chain shipment may wait outside refrigeration for a limited number of minutes, and its truck must leave before the cutoff. One rule checks both limits on every shipment.

Install the latest [FSL driver](https://docs.agent-ix.ai/fsl/guides/set-up-your-environment/) and clone this repository. From the repository root, run:

```sh
make tutorial-fulfillment-test FSL=/absolute/path/to/fsl
```

The [model description](../../tools/models/fulfillment.mjs) generates [the model](model/fulfillment.semantic-ir.json). The [rule](rules/fulfillment.fsl), [snapshots](data/) and [requests](requests/) are runnable source. One supplied snapshot meets both limits and the retained bad snapshot exceeds the truck cutoff. The separate staged synthesis case asks `fsl run` to find a finite record candidate; v0.3.1 refuses because its value-synthesis runner currently requires an integer domain (FR-194 allows finite record domains).

