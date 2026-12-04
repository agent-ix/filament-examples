---
id: refund_policy
title: "RefundPolicy"
type: part
object: part
relationships:
  - target: "ix://example/shop/FR-001"
    type: "realizes_requirement"
---

# [refund_policy] RefundPolicy

## Part

| Owner | Declared Type | Multiplicity |
|---|---|---|
| shop_service | refund_limit_check | 1..1 |
