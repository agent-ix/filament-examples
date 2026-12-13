# Pricing

## Rules

### lineTotal

A clause heading owns one fence. This one owns two.

```ix:native
language "ix:native" edition "1-draft";
profile v = "filament.value.complete/v1";

function lineTotal using v(price: Integer, quantity: Integer): Integer pure { price * quantity }
```

```ix:native
language "ix:native" edition "1-draft";
profile v = "filament.value.complete/v1";

function lineTotalAgain using v(price: Integer, quantity: Integer): Integer pure { quantity * price }
```
