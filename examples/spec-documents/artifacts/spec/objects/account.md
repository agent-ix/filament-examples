---
id: account
title: Account
object: entity
type: entity
name: Account
---
# Account

A customer account.

## Properties

| Field | Type | Multiplicity | Constraints |
|-------|------|--------------|-------------|
| account_id | Integer | 1 | identity |
| verified | Boolean | 1 | |
| balance | Integer | 1 | |

## Invariants

### positive_id

```filament
self.account_id > 0
```

### verified_balance

An account holds money only once it is verified.

```filament
self.balance > 0 implies self.verified
```
