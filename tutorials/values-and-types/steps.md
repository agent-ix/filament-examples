---
title: Values and types
type: tutorial
---

Run the typed `Price` and `Money` example from [Values and types](https://github.com/agent-ix/filament-docs/blob/main/src/content/docs/fsl/learn/values-and-types.md).
From the repository root, run `make tutorial-values-and-types-test FSL=/absolute/path/to/fsl`.
The steps use a temporary copy of `examples/shop` and check real native results. Use the latest driver; the recorded results were obtained with FSL revision `3243b38f6a5eaab3d05705817a9a3b4d1ce34109`.

## A two-item total fits Money

The `Price` amount is multiplied by a whole quantity and converted to `Money`. The expected total holds.

```bash step=price-money-correct
"$FSL" run requests/values/numbers/price-money-correct.json --format json | tee price-money-correct-result.json
```

```bash step=assert-price-money-correct
node --input-type=module <<'JS'
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
const result = JSON.parse(readFileSync('price-money-correct-result.json', 'utf8'));
assert.equal(result.format, 'filament-outcome/1');
assert.equal(result.category, 'success');
assert.deepEqual(result.diagnostics, []);
const item = result.items.find(i => i.clause === 'totalMatchesExpected');
assert.ok(item, 'the expected-total claim has an outcome');
assert.equal(item.result, 'tested');
console.log('totalMatchesExpected: tested');
JS
```

## A different expected total is refuted

The same calculation produces 39.98, so the claim that it equals 39.99 is refuted.

```bash step=price-money-wrong-total expect-exit=10
"$FSL" run requests/values/numbers/price-money-wrong-total.json --format json | tee price-money-wrong-total-result.json
```

```bash step=assert-price-money-wrong-total
node --input-type=module <<'JS'
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
const result = JSON.parse(readFileSync('price-money-wrong-total-result.json', 'utf8'));
assert.equal(result.format, 'filament-outcome/1');
assert.equal(result.category, 'violation');
assert.deepEqual(result.diagnostics, []);
const item = result.items.find(i => i.clause === 'totalMatchesWrongExpected');
assert.ok(item, 'the wrong-total claim has an outcome');
assert.equal(item.result, 'refuted');
console.log('totalMatchesWrongExpected: refuted');
JS
```

## Exact Money refuses an inexact division

Dividing 39.98 by three does not produce an exact number of cents, so the exact `Money` result is refused.

```bash step=price-money-inexact expect-exit=20
"$FSL" run requests/values/numbers/price-money-inexact.json --format json | tee price-money-inexact-result.json
```

```bash step=assert-price-money-inexact
node --input-type=module <<'JS'
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
const result = JSON.parse(readFileSync('price-money-inexact-result.json', 'utf8'));
assert.equal(result.format, 'filament-outcome/1');
assert.equal(result.category, 'refusal');
const item = result.items.find(i => i.clause === 'inexactTotal');
assert.ok(item, 'the inexact-total claim has an outcome');
assert.equal(item.result, 'declined');
assert.equal(item.cause.code, 'inexact_decimal');
console.log('inexactTotal: refused (inexact_decimal)');
JS
```
