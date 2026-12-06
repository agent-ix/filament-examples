---
title: Plan two robot routes
type: tutorial
---

Run the fleet rules against separated and colliding robots, then ask for a route exchange.
[Install the latest FSL driver](https://docs.agent-ix.ai/fsl/guides/set-up-your-environment/) and clone `https://github.com/agent-ix/filament-examples.git`.
From the repository root, run `make tutorial-robot-routes-test FSL=/absolute/path/to/fsl`.
The steps use a temporary copy of `examples/robot-routes`.

## Check separated robots

```bash step=separated output=ignore
"$FSL" run requests/separated.json --format json | tee separated-result.json
```

## Check a collision

```bash step=collision expect-exit=10 output=ignore
"$FSL" run requests/collision.json --format json | tee collision-result.json
```

## Find routes

```bash step=plan output=ignore
"$FSL" run requests/plan.json --format json | tee plan-result.json
```

## Check the returned route

```bash step=assert-plan
node --input-type=module <<'JS'
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
const p = JSON.parse(readFileSync('plan-result.json')).synthesis;
assert.equal(p.status, 'optimal');
assert.equal(p.certification, 'certified');
assert.equal(p.certificate.outcome, 'accepted');
assert.equal(p.replay.outcome, 'reproduced');
assert.equal(p.plan.length, 6);
assert.equal(p.objective.value.value, '6');
const rows = p.plan.states.map(s => s.populations[0].objects);
for (const row of rows) assert.equal(new Set(row.map(r => r.fields.cell.member)).size, 2);
for (const [i, step] of p.plan.steps.entries()) {
  const receiver = Buffer.from(step.receiver.identity, 'hex').toString();
  for (const before of rows[i]) {
    const after = rows[i + 1].find(r => r.key === before.key);
    if (before.key !== receiver) assert.deepEqual(after, before);
    else {
      const a = before.fields.cell.member, b = after.fields.cell.member;
      assert.notEqual(a, b);
      assert.equal((a === 'Junction') !== (b === 'Junction'), true);
      assert.equal(b, step.arguments[0].value.member);
    }
  }
}
for (const r of rows.at(-1)) assert.equal(r.fields.cell.member, r.fields.target.member);
console.log('optimal: 6 legal moves; every state collision free; replay reproduced; certificate accepted');
JS
```
