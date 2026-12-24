---
id: CTRL-001
title: "BrakeAt18"
type: control
object: control
relationships:
  - target: "ix://agent-ix/filament-examples/HAZ-001"
    type: "mitigates"
---
# [CTRL-001] BrakeAt18

The rule `BrakeAt18` in `rules/turbine.fsl`: at 18 RPM or above, the brake is engaged.

## Effectiveness

`not_assessed`

## Properties

| Field | Type | Multiplicity | Constraints |
|---|---|---|---|
| control_id | String | 1..1 | identity |
| effectiveness | String | 1..1 | minLength: 1 |

## Invariants

### BrakeAt18

```ocl
context Turbine
inv BrakeAt18:
  self.rpm >= 18 implies self.braking
```
