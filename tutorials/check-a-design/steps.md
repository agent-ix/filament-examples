---
title: Check a design before deployment
type: tutorial
---

This example checks architecture rules and two deployment plans against the serving requirement. The plan is supplied as input; the checker does not explore every possible interleaving. From the repository root, run `make tutorial-check-a-design-test FSL=/absolute/path/to/fsl`.

## Check the architecture

The architecture is acyclic and has an owner for each service.

```bash step=architecture-valid
"$FSL" run requests/no-cycle-ok.json --format text
```

## Check the safe plan

Replacing one instance at a time keeps the service above its minimum.

```bash step=plan-safe
"$FSL" run requests/deploy-plan-one-at-a-time.json --format text
```

## Check the adverse plan

Replacing two instances at a time drops below the minimum at step 1.

```bash step=plan-violates expect-exit=10
"$FSL" run requests/deploy-plan-two-at-a-time.json --format text
```
