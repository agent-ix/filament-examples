---
title: Check a choreography
type: tutorial
---

Compile the parts processing choreography, then run its staged behavior analysis. From the repository root, use `make tutorial-choreographies-test FSL=/absolute/path/to/fsl`.

## Check protocol structure

The source declares planning, machining, inspection and assembly roles, typed channels, compensation for scrapping, retries and a deadline.

```bash
cd examples/parts-saga
"$FSL" compile requests/protocol-compiles.json --format json
```

The compile result checks syntax and protocol structure. It does not claim that the behavior is safe.

## Behavior analysis is staged

The real analysis request is in CI's staged layer. The pinned driver currently refuses it before producing a behavior verdict. The case records today's exit code and the exit code expected when the capability is ready; no result is simulated.

```bash
"$FSL" analyze requests/analyze/saga-deadlock-free.json --format json
```

The staged case is linked to PLAT-1752. Publish a behavior verdict only after the request returns one from the real analyzer.
