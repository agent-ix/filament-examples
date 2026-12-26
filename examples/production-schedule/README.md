# Production schedule

A machine has a planned maintenance window. Each production job must finish before the window starts or begin after it ends.

Install the latest [FSL driver](https://docs.agent-ix.ai/fsl/guides/set-up-your-environment/) and clone this repository. From the repository root, run:

```sh
make tutorial-maintenance-test FSL=/absolute/path/to/fsl
```

The [model description](../../tools/models/production.mjs) generates [the model](model/production.semantic-ir.json). The [rule](rules/maintenance.fsl), [snapshots](data/) and [requests](requests/) are runnable source. One supplied snapshot schedules the job outside the window and the retained bad snapshot overlaps it. The case `staged-maintenance-schedule` asks `fsl run` to synthesize a finite record candidate.

