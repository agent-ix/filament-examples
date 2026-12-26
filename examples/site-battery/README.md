# Site battery

A site battery follows a charging schedule. Each step must keep the state of charge at or above its floor, and charge power may change by at most the ramp limit from the previous step.

Install the latest [FSL driver](https://docs.agent-ix.ai/fsl/guides/set-up-your-environment/) and clone this repository. From the repository root, run:

```sh
make tutorial-battery-test FSL=/absolute/path/to/fsl
```

The [model description](../../tools/models/battery.mjs) generates [the model](model/battery.semantic-ir.json). The [rule](rules/battery.fsl), [snapshots](data/) and [requests](requests/) are runnable source. One supplied snapshot holds, one drops below the charge floor and one exceeds the ramp limit. The case `staged-battery-candidate` asks `fsl run` to synthesize a finite record candidate.

