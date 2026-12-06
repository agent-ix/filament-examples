---
title: Check a process rule
type: tutorial
---

This example checks a safety rule over work orders and compiles the parts protocol. It does not run a timed process or export one to a workflow engine. From the repository root, run `make tutorial-process-steps-test FSL=/absolute/path/to/fsl`.

## Check a tracked rework

The work order's reworked part is tracked, so `ReworkedPartsAreTracked` holds.

```bash step=tracked-rework
"$FSL" run requests/jobs-rework-tracked.json --format text
```

## Check an untracked rework

The adverse request leaves the rework count at zero. The same rule is violated.

```bash step=untracked-rework expect-exit=10
"$FSL" run requests/jobs-rework-untracked.json --format text
```

## Check the protocol

The protocol compiler accepts the roles and steps in this process description.

```bash step=process-protocol
"$FSL" compile requests/protocol-compiles.json --format text
```
