# Production schedule

A machine has a planned maintenance window. Each production job must finish before the window starts or begin after it ends.

Install the latest [FSL driver](https://docs.agent-ix.ai/fsl/guides/set-up-your-environment/) and clone this repository. From the repository root, run:

```sh
make tutorial-maintenance-test FSL=/absolute/path/to/fsl
```

The [model description](../../tools/models/production.mjs) generates [the model](model/production.semantic-ir.json). The [rule](rules/maintenance.fsl), [snapshots](data/) and [requests](requests/) are runnable source. One supplied snapshot schedules the job outside the window and the retained bad snapshot overlaps it. The separate staged synthesis case asks `fsl run` to find a finite record candidate; v0.3.1 refuses because its value-synthesis runner currently requires an integer domain (FR-194 allows finite record domains).

