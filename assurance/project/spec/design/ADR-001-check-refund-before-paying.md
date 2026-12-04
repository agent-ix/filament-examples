---
id: ADR-001
title: "Check the refund amount against the amount paid before paying out"
type: ADR
relationships:
  - target: "ix://example/shop/FR-001"
    type: "realizes_requirement"
---

# ADR-001: Check the refund amount against the amount paid before paying out

## Status

Accepted, 2026-11-14.

## Context

A refund larger than the amount paid for the order loses the shop money.

## Decision

The refund function compares the requested amount with the amount paid and refuses the refund when the amount is larger, before it pays anything out.

## Consequences

The rule lives in one function, `src/refund.mjs`, and the two tests of `FR-001` cover it.
