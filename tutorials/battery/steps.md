---
title: Keep a site battery within its operating limits
type: tutorial
---

Check a battery charge floor and power-ramp limit on recorded schedules.
From the repository root, run `make tutorial-battery-test FSL=/absolute/path/to/fsl`.
The steps run in a temporary copy of `examples/site-battery`.

## Record the driver version

```bash step=fsl-version
"$FSL" --version
```

## Check a schedule that holds

The stored charge is above its reserve, and charge power changes by less than the ramp limit.

```bash step=battery-in-range
"$FSL" run requests/battery-in-range.json --format json | tee battery-in-range-result.json
```

```bash step=assert-battery-in-range
node --input-type=module <<'JS'
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
const result = JSON.parse(readFileSync('battery-in-range-result.json', 'utf8'));
assert.equal(result.category, 'success');
assert.equal(result.items[0].clause, 'BatteryScheduleSafe');
assert.equal(result.items[0].result, 'tested');
JS
```

## Check a low reserve

The preserved adverse schedule stores 10 units of energy against a required reserve of 20.

```bash step=battery-below-floor-violation expect-exit=10
"$FSL" run requests/battery-below-floor-violation.json --format json | tee battery-floor-breach-result.json
```

```bash step=assert-battery-floor-breach
node --input-type=module <<'JS'
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
const result = JSON.parse(readFileSync('battery-floor-breach-result.json', 'utf8'));
assert.equal(result.category, 'violation');
assert.equal(result.items[0].clause, 'BatteryScheduleSafe');
assert.equal(result.items[0].result, 'refuted');
JS
```

## Check a power ramp

The charge-power change exceeds the configured ramp limit.

```bash step=battery-ramp-exceeded expect-exit=10
"$FSL" run requests/battery-ramp-exceeded.json --format json | tee battery-ramp-result.json
```

```bash step=assert-battery-ramp-exceeded
node --input-type=module <<'JS'
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
const result = JSON.parse(readFileSync('battery-ramp-result.json', 'utf8'));
assert.equal(result.category, 'violation');
assert.equal(result.items[0].result, 'refuted');
JS
```
