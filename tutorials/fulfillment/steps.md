---
title: Check cold-chain fulfillment rules
type: tutorial
---

Check a shipment's maximum cold-chain wait and truck departure cutoff.
From the repository root, run `make tutorial-fulfillment-test FSL=/absolute/path/to/fsl`.
The steps run in a temporary copy of `examples/cold-chain-fulfillment`.

## Record the driver version

```bash step=fsl-version
"$FSL" --version
```

## Check an on-time shipment

The shipment waits 12 minutes and departs before its cutoff.

```bash step=fulfillment-on-time
"$FSL" run requests/fulfillment-on-time.json --format json | tee fulfillment-on-time-result.json
```

```bash step=assert-fulfillment-on-time
node --input-type=module <<'JS'
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
const result = JSON.parse(readFileSync('fulfillment-on-time-result.json', 'utf8'));
assert.equal(result.category, 'success');
assert.equal(result.items[0].clause, 'ColdChainAndCutoff');
assert.equal(result.items[0].result, 'tested');
JS
```

## Check an excessive cold-chain wait

The shipment waits 25 minutes, above its 20-minute limit.

```bash step=cold-wait-exceeded expect-exit=10
"$FSL" run requests/cold-wait-exceeded.json --format json | tee cold-wait-result.json
```

```bash step=assert-cold-wait-exceeded
node --input-type=module <<'JS'
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
const result = JSON.parse(readFileSync('cold-wait-result.json', 'utf8'));
assert.equal(result.category, 'violation');
assert.equal(result.items[0].result, 'refuted');
JS
```

## Check a missed truck cutoff

The preserved adverse shipment waits 18 minutes within its 20-minute limit, but departs at minute 650 after the truck cutoff at minute 600.

```bash step=fulfillment-plan-cutoff-violation expect-exit=10
"$FSL" run requests/fulfillment-plan-cutoff-violation.json --format json | tee fulfillment-cutoff-result.json
```

```bash step=assert-fulfillment-cutoff
node --input-type=module <<'JS'
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
const result = JSON.parse(readFileSync('fulfillment-cutoff-result.json', 'utf8'));
assert.equal(result.category, 'violation');
assert.equal(result.items[0].clause, 'ColdChainAndCutoff');
assert.equal(result.items[0].result, 'refuted');
JS
```
