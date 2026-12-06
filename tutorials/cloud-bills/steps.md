---
title: Choose cloud capacity
type: tutorial
---

Check capacity against load, then minimize the cost of two hours of replicas.
[Install the latest FSL driver](https://docs.agent-ix.ai/fsl/guides/set-up-your-environment/) and clone `https://github.com/agent-ix/filament-examples.git`.
From the repository root, run `make tutorial-cloud-bills-test FSL=/absolute/path/to/fsl`.
The steps use a temporary copy of `examples/cloud-bills`.

## Check peak capacity

```bash step=compile output=ignore
"$FSL" compile requests/compile.json --format json
```

```bash step=peak output=ignore
"$FSL" run requests/peak.json --format json | tee peak-result.json
```

## Check insufficient capacity

```bash step=overloaded expect-exit=10 output=ignore
"$FSL" run requests/overloaded.json --format json | tee overloaded-result.json
```

## Minimize cost

```bash step=plan output=ignore
"$FSL" run requests/plan.json --format json | tee plan-result.json
```

## Check the returned bill and capacity

```bash step=assert-plan
node --input-type=module <<'JS'
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
const p = JSON.parse(readFileSync('plan-result.json')).synthesis;
assert.equal(p.status, 'optimal');
assert.equal(p.certification, 'certified');
assert.equal(p.certificate.outcome, 'accepted');
assert.equal(p.replay.outcome, 'reproduced');
assert.equal(p.plan.length, 2);
assert.deepEqual(p.objective.value, {type: 'decimal', coefficient: '60', scale: '2'});
const counts = p.plan.steps.map(s => Number(s.arguments[0].value.value));
assert.deepEqual(counts, [2, 4]);
assert.equal(counts.reduce((a, n) => a + n * 10, 0), 60);
for (const [i, n] of counts.entries()) {
  assert.ok(n >= 2);
  assert.ok(n * 50 * 5 >= [60, 160][i] * 6);
  const fields = p.plan.states[i + 1].populations[0].objects[0].fields;
  assert.equal(Number(fields.hour.value), i + 1);
  assert.equal(Number(fields.replicas.value), n);
}
console.log('optimal: $0.60; replicas 2,4; capacity and floor hold; replay reproduced; certificate accepted');
JS
```
