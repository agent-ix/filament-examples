---
title: Interlocks proven before the line runs
type: tutorial
---

Run from the repository root with `make tutorial-interlocks-test FSL=/absolute/path/to/fsl`.
The steps use a temporary copy of `examples/cell` and check real native results.
Use the latest driver from the setup guide. The recorded results were obtained with driver 0.2.0, FSL revision 3243b38f6a5eaab3d05705817a9a3b4d1ce34109.

## arm-interlock

Keep both operation guards. The safety claim holds over every reachable behavior.

```bash step=arm-interlock
"$FSL" analyze requests/analyze/arm-interlock.json --format json | tee arm-interlock-result.json
```

```bash step=assert-arm-interlock
node --input-type=module <<'JS'
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
const result = JSON.parse(readFileSync('arm-interlock-result.json', 'utf8'));
assert.equal(result.format, 'filament-outcome/1');
assert.equal(result.category, 'success');
assert.deepEqual(result.diagnostics, []);
const item = result.items.find(i => i.claim_name === 'ArmOutsideWhileCycling');
assert.ok(item, 'the requested claim has an outcome');
assert.equal(item.record.result, 'proved');
assert.equal(item.record.basis.type, 'exhaustive');
assert.equal(item.record.certification, 'certified');
assert.equal(item.certificate.accepted, true);
console.log('ArmOutsideWhileCycling: proved');
JS
```

## arm-interlock-faulty

Remove one operation guard. The same safety claim is violated.

```bash step=arm-interlock-faulty expect-exit=10
"$FSL" analyze requests/analyze/arm-interlock-faulty.json --format json | tee arm-interlock-faulty-result.json
```

```bash step=assert-arm-interlock-faulty
node --input-type=module <<'JS'
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
const result = JSON.parse(readFileSync('arm-interlock-faulty-result.json', 'utf8'));
assert.equal(result.format, 'filament-outcome/1');
assert.equal(result.category, 'violation');
assert.deepEqual(result.diagnostics, []);
const item = result.items.find(i => i.claim_name === 'ArmOutsideWhileCycling');
assert.ok(item, 'the requested claim has an outcome');
assert.equal(item.record.result, 'refuted');
assert.equal(item.replay.reproduced, true);
assert.deepEqual(item.counterexample.prefix.map(s => s.transition.operation.split('/').at(-1)), ["startCycle","enterArm"]);
console.log('ArmOutsideWhileCycling: refuted');
JS
```

