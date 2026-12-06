---
title: Check that robots never collide
type: tutorial
---

Check two robots in different cells, place them together in the junction, and check their exchanged end positions.
[Set up the latest FSL driver](https://docs.agent-ix.ai/fsl/guides/set-up-your-environment/), then clone `https://github.com/agent-ix/filament-examples.git`.
From the repository root, run `make tutorial-robots-never-collide-test FSL=/absolute/path/to/fsl`.
The steps use a temporary copy of `examples/robot-routes`.

## Check separated robots

```bash step=separated
"$FSL" run requests/separated.json | tee separated-result.txt
```

```bash step=assert-separated
grep -q 'clause NoSharedCell$' separated-result.txt
grep -q 'tested (success)' separated-result.txt
```

## Place both robots in the junction

```bash step=collision expect-exit=10
"$FSL" run requests/collision.json | tee collision-result.txt
```

```bash step=assert-collision
grep -q 'clause NoSharedCell$' collision-result.txt
grep -q 'refuted (violation)' collision-result.txt
```

## Check the exchanged end positions

```bash step=arrived
"$FSL" run requests/arrived.json | tee arrived-result.txt
```

```bash step=assert-arrived
grep -q 'tested (success)' arrived-result.txt
```
