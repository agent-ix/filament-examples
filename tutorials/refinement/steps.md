---
title: Check a refinement
type: tutorial
---

Run the refinement cases with `make tutorial-refinement-test FSL=/absolute/path/to/fsl`.

## A client that charges once

```bash
cd examples/shop
"$FSL" analyze requests/analyze/client-charges-once.json --format json
```

FSL explores the retrying client and checks its mapping to the single-charge specification.

## A client that charges twice

```bash
"$FSL" analyze requests/analyze/client-charges-twice.json --format json
```

The duplicate charge violates the specification. Both verdicts are recorded in the example manifest and checked for drift.
