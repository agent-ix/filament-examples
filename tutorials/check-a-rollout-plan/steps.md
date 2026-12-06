---
title: Check a rollout plan against policy
type: tutorial
---

This example checks a proposed rollout plan against a minimum-serving rule. The plan is input to the checker; no agent proposes or optimizes it. From the repository root, run `make tutorial-check-a-rollout-plan-test FSL=/absolute/path/to/fsl`.

## Check a rollout one instance at a time

The supplied plan preserves the service's minimum serving capacity after every step.

```bash step=rollout-accepted
"$FSL" run requests/deploy-plan-one-at-a-time.json --format text
```

## Check a rollout two instances at a time

This independently supplied plan violates the policy at step 1.

```bash step=rollout-rejected expect-exit=10
"$FSL" run requests/deploy-plan-two-at-a-time.json --format text
```
