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

The schedule stores less energy than the required reserve.

```bash step=battery-floor-breach expect-exit=10
"$FSL" run requests/battery-floor-breach.json --format json | tee battery-floor-breach-result.json
```

```bash step=assert-battery-floor-breach
node --input-type=module <<'JS'
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
const result = JSON.parse(readFileSync('battery-floor-breach-result.json', 'utf8'));
assert.equal(result.category, 'violation');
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

## Check the optimizer case

This current candidate breaches the reserve. The staged manifest records the result until schedule optimization can choose a safe candidate.

```bash step=staged-battery-candidate expect-exit=10
"$FSL" run requests/staged-battery-candidate.json --format json | tee battery-optimizer-result.json
```

```bash step=assert-staged-battery-candidate
node --input-type=module <<'JS'
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
const result = JSON.parse(readFileSync('battery-optimizer-result.json', 'utf8'));
assert.equal(result.category, 'violation');
assert.equal(result.items[0].result, 'refuted');
JS
```
