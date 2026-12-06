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

The compile result checks syntax and protocol structure. It does not analyze behavior.
