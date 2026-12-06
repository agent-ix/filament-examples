---
title: Check a recorded trace
type: tutorial
---

This example checks a rule against three recorded rover traces: a timely stop, a late stop, and a recording that ends before the rule can be decided. From the repository root, run `make tutorial-trace-evidence-test FSL=/absolute/path/to/fsl`.

## Replay a trace that satisfies the rule

The rover stops within three control steps after lidar is lost.

```bash step=stop-in-time
"$FSL" run requests/safe-stop-in-time.json --format text
```

## Replay an adverse trace

The rover is still driving four steps after lidar is lost, so the rule is violated.

```bash step=stop-late expect-exit=10
"$FSL" run requests/safe-stop-late.json --format text
```

## Read an incomplete recording

The recording ends before the rule can be decided. The result is pending, not a pass.

```bash step=recording-ends-early
"$FSL" run requests/recording-cut-short.json --format text
```
