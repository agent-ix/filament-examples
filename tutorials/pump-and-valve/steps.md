---
title: Pump and valve logic checked before commissioning
type: tutorial
---

Run from the repository root with `make tutorial-pump-and-valve-test FSL=/absolute/path/to/fsl`.
The steps use a temporary copy of `examples/plant` and check real native results.
Use the latest driver from the setup guide. The recorded results were obtained with driver 0.2.0, FSL revision 3243b38f6a5eaab3d05705817a9a3b4d1ce34109.

## pump-open-valve

The supplied state satisfies the invariant.

```bash step=pump-open-valve
"$FSL" run requests/pump-open-valve.json --format json | tee pump-open-valve-result.json
```

```bash step=assert-pump-open-valve
node --input-type=module <<'JS'
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
const result = JSON.parse(readFileSync('pump-open-valve-result.json', 'utf8'));
assert.equal(result.format, 'filament-outcome/1');
assert.equal(result.category, 'success');
assert.deepEqual(result.diagnostics, []);
const item = result.items.find(i => i.clause === 'NoDeadhead');
assert.ok(item, 'the requested claim has an outcome');
assert.equal(item.result, 'tested');
console.log('NoDeadhead: tested');
JS
```

## pump-closed-valve

The supplied state violates the invariant.

```bash step=pump-closed-valve expect-exit=10
"$FSL" run requests/pump-closed-valve.json --format json | tee pump-closed-valve-result.json
```

```bash step=assert-pump-closed-valve
node --input-type=module <<'JS'
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
const result = JSON.parse(readFileSync('pump-closed-valve-result.json', 'utf8'));
assert.equal(result.format, 'filament-outcome/1');
assert.equal(result.category, 'violation');
assert.deepEqual(result.diagnostics, []);
const item = result.items.find(i => i.clause === 'NoDeadhead');
assert.ok(item, 'the requested claim has an outcome');
assert.equal(item.result, 'refuted');
console.log('NoDeadhead: refuted');
JS
```

## level-below-limit

The supplied state satisfies the invariant.

```bash step=level-below-limit
"$FSL" run requests/level-below-limit.json --format json | tee level-below-limit-result.json
```

```bash step=assert-level-below-limit
node --input-type=module <<'JS'
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
const result = JSON.parse(readFileSync('level-below-limit-result.json', 'utf8'));
assert.equal(result.format, 'filament-outcome/1');
assert.equal(result.category, 'success');
assert.deepEqual(result.diagnostics, []);
const item = result.items.find(i => i.clause === 'TankBelowHighHigh');
assert.ok(item, 'the requested claim has an outcome');
assert.equal(item.result, 'tested');
console.log('TankBelowHighHigh: tested');
JS
```

## level-at-limit

The supplied state violates the invariant.

```bash step=level-at-limit expect-exit=10
"$FSL" run requests/level-at-limit.json --format json | tee level-at-limit-result.json
```

```bash step=assert-level-at-limit
node --input-type=module <<'JS'
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
const result = JSON.parse(readFileSync('level-at-limit-result.json', 'utf8'));
assert.equal(result.format, 'filament-outcome/1');
assert.equal(result.category, 'violation');
assert.deepEqual(result.diagnostics, []);
const item = result.items.find(i => i.clause === 'TankBelowHighHigh');
assert.ok(item, 'the requested claim has an outcome');
assert.equal(item.result, 'refuted');
console.log('TankBelowHighHigh: refuted');
JS
```

## close-guarded

Keep both operation guards. The safety claim holds over every reachable behavior.

```bash step=close-guarded
"$FSL" analyze requests/analyze/close-guarded.json --format json | tee close-guarded-result.json
```

```bash step=assert-close-guarded
node --input-type=module <<'JS'
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
const result = JSON.parse(readFileSync('close-guarded-result.json', 'utf8'));
assert.equal(result.format, 'filament-outcome/1');
assert.equal(result.category, 'success');
assert.deepEqual(result.diagnostics, []);
const item = result.items.find(i => i.claim_name === 'NeverDeadheads');
assert.ok(item, 'the requested claim has an outcome');
assert.equal(item.record.result, 'proved');
assert.equal(item.record.basis.type, 'exhaustive');
assert.equal(item.record.certification, 'certified');
assert.equal(item.certificate.accepted, true);
console.log('NeverDeadheads: proved');
JS
```

## close-unguarded

Remove one operation guard. The same safety claim is violated.

```bash step=close-unguarded expect-exit=10
"$FSL" analyze requests/analyze/close-unguarded.json --format json | tee close-unguarded-result.json
```

```bash step=assert-close-unguarded
node --input-type=module <<'JS'
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
const result = JSON.parse(readFileSync('close-unguarded-result.json', 'utf8'));
assert.equal(result.format, 'filament-outcome/1');
assert.equal(result.category, 'violation');
assert.deepEqual(result.diagnostics, []);
const item = result.items.find(i => i.claim_name === 'NeverDeadheads');
assert.ok(item, 'the requested claim has an outcome');
assert.equal(item.record.result, 'refuted');
assert.equal(item.replay.reproduced, true);
assert.deepEqual(item.counterexample.prefix.map(s => s.transition.operation.split('/').at(-1)), ["openValve","startPump","closeValve"]);
console.log('NeverDeadheads: refuted');
JS
```

