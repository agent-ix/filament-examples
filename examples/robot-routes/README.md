# Robot routes

Two robots exchange West and East through a junction with a passing bay. Each move changes only its receiver's cell. The destination must be adjacent and unoccupied.

Install the latest [FSL driver](https://docs.agent-ix.ai/fsl/guides/set-up-your-environment/) and clone this repository. From the repository root, run:

```sh
make tutorial-robots-never-collide-test FSL=/absolute/path/to/fsl
make tutorial-robot-routes-test FSL=/absolute/path/to/fsl
```

The [model description](../../tools/models/robot-routes.mjs) generates [the model](model/fleet.semantic-ir.json). The [rules](rules/routes.fsl), [snapshots](data/) and [requests](requests/) are runnable source. The synthesis declaration searches exchanges of at most six moves. The invariant rejects two robots in one cell.

<!-- output: separated -->
<!-- /output -->
