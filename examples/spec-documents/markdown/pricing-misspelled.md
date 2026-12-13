# Pricing

## Rules

### lineTotal

A line costs its unit price times its quantity.

```ix:native
language "ix:native" edition "1-draft";
profile v = "filament.value.complete/v1";

function lineTotal using v(price: Integer, quantity: Integer): Integer pure { price * quantity }
```

### discountNeverRaises

A discount never raises the price. The rule misspells `price`.

```ix:native
language "ix:native" edition "1-draft";
profile v = "filament.value.complete/v1";

function discountNeverRaises using v(price: Integer, off: Integer): Boolean pure { off >= 0 implies price - off <= pricee }
```
