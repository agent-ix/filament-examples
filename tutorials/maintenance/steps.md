---
title: Schedule production around maintenance
type: tutorial
---

Check whether a production job overlaps a machine maintenance window.
From the repository root, run `make tutorial-maintenance-test FSL=/absolute/path/to/fsl`.
The steps run in a temporary copy of `examples/production-schedule`.

## Record the driver version

```bash step=fsl-version
"$FSL" --version
```

## Check a job before maintenance

The job ends before the machine enters maintenance.

```bash step=maintenance-safe
"$FSL" run requests/maintenance-safe.json --format json | tee maintenance-safe-result.json
```

```bash step=assert-maintenance-safe
node --input-type=module <<'JS'
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
const result = JSON.parse(readFileSync('maintenance-safe-result.json', 'utf8'));
assert.equal(result.category, 'success');
assert.equal(result.items[0].clause, 'RespectsMaintenance');
assert.equal(result.items[0].result, 'tested');
JS
```

## Check a job that overlaps maintenance

This independent job runs from hour 11 to 13 during a maintenance window from hour 10 to 12.

```bash step=maintenance-overlap expect-exit=10
"$FSL" run requests/maintenance-overlap.json --format json | tee maintenance-overlap-result.json
```

```bash step=assert-maintenance-overlap
node --input-type=module <<'JS'
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
const result = JSON.parse(readFileSync('maintenance-overlap-result.json', 'utf8'));
assert.equal(result.category, 'violation');
assert.equal(result.items[0].clause, 'RespectsMaintenance');
assert.equal(result.items[0].result, 'refuted');
JS
```

## Check the staged schedule candidate

The staged candidate is scheduled from hour 9 to hour 11. Maintenance starts at hour 10.

```bash step=staged-maintenance-schedule expect-exit=10
"$FSL" run requests/staged-maintenance-schedule.json --format json | tee maintenance-overlap-result.json
```

```bash step=assert-staged-maintenance
node --input-type=module <<'JS'
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
const result = JSON.parse(readFileSync('maintenance-overlap-result.json', 'utf8'));
assert.equal(result.category, 'violation');
assert.equal(result.items[0].result, 'refuted');
JS
```

The staged manifest records this candidate until an optimizer can select a schedule that avoids maintenance.
