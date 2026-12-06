---
title: Check a probability bound
type: tutorial
---

Run the exact probability examples with `make tutorial-probability-test FSL=/absolute/path/to/fsl`.

## A bound that holds

```bash
cd examples/architecture
"$FSL" analyze requests/availability-holds.json --limit accounting.work_units=2000000 --format json
```

Ten successful calls each with probability 0.999 meet the 0.99 bound.

## A bound that fails

```bash
"$FSL" analyze requests/staged-availability-missed.json --limit accounting.work_units=2000000 --format json
```

This request gives the same system a 0.999 threshold, which its ten-call availability misses. The recorded verdict and exit code are checked for drift.
