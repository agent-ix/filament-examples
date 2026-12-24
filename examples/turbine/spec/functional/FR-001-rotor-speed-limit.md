---
id: FR-001
title: "Rotor speed limit"
type: FR
relationships:
  - target: "ix://agent-ix/filament-examples/CTRL-001"
    type: "satisfies"
---
# [FR-001] Rotor speed limit

## Description

While the rotor speed is 18 RPM or higher, the turbine shall engage the brake.

The requirement is the rule `BrakeAt18` in `rules/turbine.fsl`.

## Acceptance Criteria

| ID | Criteria | Verification |
|----|----------|--------------|
| FR-001-AC-1 | The brake is off after a 17 RPM reading and on after an 18 or 19 RPM reading, and `BrakeAt18` holds for each resulting state | Test |

## Dependencies

- [CTRL-001](../controls/CTRL-001-brake-at-18.md), the rule `BrakeAt18`
