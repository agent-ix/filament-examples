---
title: Plan two robot routes
type: tutorial
---

Run the fleet rules against separated and colliding robots, then ask for a route exchange.
From the repository root, run `make tutorial-robot-routes-test FSL=/absolute/path/to/fsl`.
The steps use a temporary copy of `examples/robot-routes`.

## Check separated robots

```bash step=separated output=ignore
"$FSL" run requests/separated.json --format json | tee separated-result.json
```

## Check a collision

```bash step=collision expect-exit=10 output=ignore
"$FSL" run requests/collision.json --format json | tee collision-result.json
```

## Find routes

```bash step=plan output=ignore
"$FSL" run requests/plan.json --format json | tee plan-result.json
```
