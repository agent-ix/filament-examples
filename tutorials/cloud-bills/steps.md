---
title: Choose cloud capacity
type: tutorial
---

Check capacity against load, then minimize the cost of two hours of replicas.
From the repository root, run `make tutorial-cloud-bills-test FSL=/absolute/path/to/fsl`.
The steps use a temporary copy of `examples/cloud-bills`.

## Check peak capacity

```bash step=compile output=ignore
"$FSL" compile requests/compile.json --format json
```

```bash step=peak output=ignore
"$FSL" run requests/peak.json --format json | tee peak-result.json
```

## Check insufficient capacity

```bash step=overloaded expect-exit=10 output=ignore
"$FSL" run requests/overloaded.json --format json | tee overloaded-result.json
```

## Minimize cost

```bash step=plan output=ignore
"$FSL" run requests/plan.json --format json | tee plan-result.json
```
