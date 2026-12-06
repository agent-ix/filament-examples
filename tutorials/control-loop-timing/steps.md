---
title: Check control-loop timing
type: tutorial
---

From the repository root run `make tutorial-control-loop-timing-test FSL=/absolute/path/to/fsl`. The steps run in a temporary copy of `examples/rover`. Install the latest driver using the docs setup guide. These recorded results use driver 0.2.0, FSL revision 3243b38f6a5eaab3d05705817a9a3b4d1ce34109, with fsl-analyze 0.3.0 for the task set.

## Check the paired inputs

Both the recorded-trace request and the monitor feed contain the same timestamped rover readings. The adverse trace changes only stopped at 200 ms, delaying the first stop until 201 ms. The first reading is the lidar-loss anchor.

```bash step=check-fixtures
node --input-type=module <<'JS'
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
const traces = [];
for (const name of ['in-time', 'late']) {
  const request = JSON.parse(readFileSync('requests/safe-stop-ms-' + name + '.json'));
  const trace = request.request.clause.selection.temporal.trace.timestamped;
  const feed = readFileSync('records/safe-stop-ms-' + name + '.jsonl', 'utf8').trim().split('\n').map(JSON.parse);
  assert.deepEqual(feed.filter(r => r.observation).map(r => ({position: r.observation, stamp: r.stamp})), trace.observations);
  assert.deepEqual(feed.find(r => r.progress).progress, trace.progress);
  assert.equal(trace.observations[0].stamp, 0);
  assert.equal(trace.observations[0].position.sample.lidarOk.boolean, false);
  assert.deepEqual(trace.observations.map(r => r.stamp), [0, 100, 200, 201]);
  assert.equal(trace.binding.clock, 'rover-ms');
  assert.equal(trace.binding.parameters.timestamp_unit, 'ms');
  traces.push(trace);
}
assert.equal(traces[0].observations[2].position.sample.stopped.boolean, true);
assert.equal(traces[1].observations[2].position.sample.stopped.boolean, false);
traces[1].observations[2].position.sample.stopped.boolean = true;
assert.deepEqual(traces[0], traces[1]);
const source = readFileSync('rules/control-loop.fsl', 'utf8');
assert.equal(readFileSync('rules/control-loop-overloaded.fsl', 'utf8'), source.replace('wcet 3 ms priority 2', 'wcet 12 ms priority 2'));
console.log('deadline inputs differ only at 200 ms; task sets differ only in stopMonitor WCET');
JS
```

## safe-stop-ms-in-time

```bash step=safe-stop-ms-in-time
"$FSL" run requests/safe-stop-ms-in-time.json --format json | tee safe-stop-ms-in-time-result.json
```

```bash step=assert-safe-stop-ms-in-time
node --input-type=module <<'JS'
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
const result = JSON.parse(readFileSync('safe-stop-ms-in-time-result.json', 'utf8'));
assert.equal(result.format, 'filament-outcome/1');
assert.equal(result.category, 'success');
assert.deepEqual(result.diagnostics, []);
const item = result.items.find(i => i.clause === 'SafeStopWithin200ms');
assert.ok(item);
assert.equal(item.result, 'tested');
console.log('safe-stop-ms-in-time: holds');
JS
```

## safe-stop-ms-late

```bash step=safe-stop-ms-late expect-exit=10
"$FSL" run requests/safe-stop-ms-late.json --format json | tee safe-stop-ms-late-result.json
```

```bash step=assert-safe-stop-ms-late
node --input-type=module <<'JS'
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
const result = JSON.parse(readFileSync('safe-stop-ms-late-result.json', 'utf8'));
assert.equal(result.format, 'filament-outcome/1');
assert.equal(result.category, 'violation');
assert.deepEqual(result.diagnostics, []);
const item = result.items.find(i => i.clause === 'SafeStopWithin200ms');
assert.ok(item);
assert.equal(item.result, 'refuted');
console.log('safe-stop-ms-late: violated');
JS
```

## safe-stop-ms-monitor-in-time

```bash step=safe-stop-ms-monitor-in-time
"$FSL" monitor requests/safe-stop-ms-monitor-in-time.json --input records/safe-stop-ms-in-time.jsonl --format json | tee safe-stop-ms-monitor-in-time-result.jsonl
```

```bash step=assert-safe-stop-ms-monitor-in-time
node --input-type=module <<'JS'
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
const rows = readFileSync('safe-stop-ms-monitor-in-time-result.jsonl', 'utf8').trim().split('\n').map(JSON.parse);
const summary = rows.find(r => r.format === 'filament.monitor-summary/1');
assert.ok(summary);
assert.equal(summary.refused, 0);
assert.equal(summary.records, 6);
const item = summary.clauses.find(r => r.clause === 'SafeStopWithin200ms');
assert.equal(item.category, 'success');
assert.equal(item.settled, true);
assert.ok(rows.some(r => r.format === 'filament.monitor-event/1' && !r.settled && r.category === 'pending'));
const event = rows.find(r => r.format === 'filament.monitor-event/1' && r.settled);
assert.ok(event);
assert.equal(event.category, 'success');
assert.equal(event.record, 2);
console.log('safe-stop-ms-monitor-in-time: holds');
JS
```

## safe-stop-ms-monitor-late

```bash step=safe-stop-ms-monitor-late expect-exit=10
"$FSL" monitor requests/safe-stop-ms-monitor-late.json --input records/safe-stop-ms-late.jsonl --format json | tee safe-stop-ms-monitor-late-result.jsonl
```

```bash step=assert-safe-stop-ms-monitor-late
node --input-type=module <<'JS'
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
const rows = readFileSync('safe-stop-ms-monitor-late-result.jsonl', 'utf8').trim().split('\n').map(JSON.parse);
const summary = rows.find(r => r.format === 'filament.monitor-summary/1');
assert.ok(summary);
assert.equal(summary.refused, 0);
assert.equal(summary.records, 6);
const item = summary.clauses.find(r => r.clause === 'SafeStopWithin200ms');
assert.equal(item.category, 'violation');
assert.equal(item.settled, true);
assert.ok(rows.some(r => r.format === 'filament.monitor-event/1' && !r.settled && r.category === 'pending'));
const event = rows.find(r => r.format === 'filament.monitor-event/1' && r.settled);
assert.ok(event);
assert.equal(event.category, 'violation');
assert.equal(event.record, 4);
console.log('safe-stop-ms-monitor-late: violated');
JS
```

## control-loop-schedulable

```bash step=control-loop-schedulable
"$FSL" analyze requests/analyze/control-loop-schedulable.json --format json | tee control-loop-schedulable-result.json
```

```bash step=assert-control-loop-schedulable
node --input-type=module <<'JS'
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
const result = JSON.parse(readFileSync('control-loop-schedulable-result.json', 'utf8'));
assert.equal(result.format, 'filament-outcome/1');
assert.equal(result.category, 'success');
assert.deepEqual(result.diagnostics, []);
for (const name of ['ControlFp', 'StopMonitorFast']) {
  const item = result.items.find(i => i.claim_name === name);
  assert.ok(item);
  assert.equal(item.record.result, 'proved');
  assert.equal(item.record.certification, 'certified');
  assert.equal(item.record.basis.type, 'closed-form');
}
console.log('control-loop-schedulable: holds');
JS
```

## control-loop-overloaded

```bash step=control-loop-overloaded expect-exit=10
"$FSL" analyze requests/analyze/control-loop-overloaded.json --format json | tee control-loop-overloaded-result.json
```

```bash step=assert-control-loop-overloaded
node --input-type=module <<'JS'
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
const result = JSON.parse(readFileSync('control-loop-overloaded-result.json', 'utf8'));
assert.equal(result.format, 'filament-outcome/1');
assert.equal(result.category, 'violation');
assert.deepEqual(result.diagnostics, []);
for (const name of ['ControlFp', 'StopMonitorFast']) {
  const item = result.items.find(i => i.claim_name === name);
  assert.ok(item);
  assert.equal(item.record.result, 'refuted');
}
console.log('control-loop-overloaded: violated');
JS
```

## Feed the monitor while its input remains open

This producer sends the first real JSONL record, waits for the monitor's pending event before sending the rest, then checks the final summary and exit. The same native monitor consumes both feeds; no result is fabricated.

```bash step=live-feed
node --input-type=module <<'JS'
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { spawn } from 'node:child_process';
for (const name of ['in-time', 'late']) {
  const lines = readFileSync('records/safe-stop-ms-' + name + '.jsonl', 'utf8').trim().split('\n');
  const child = spawn(process.env.FSL, ['monitor', 'requests/safe-stop-ms-monitor-' + name + '.json', '--format', 'json']);
  let output = '', errors = '', first;
  const pending = new Promise(resolve => { first = resolve; });
  const finished = new Promise((resolve, reject) => { child.once('close', resolve); child.once('error', reject); });
  child.stdout.on('data', chunk => {
    output += chunk.toString();
    if (output.includes('\n')) first(JSON.parse(output.split('\n')[0]));
  });
  child.stderr.on('data', chunk => { errors += chunk.toString(); });
  let timer;
  try {
    child.stdin.write(lines[0] + '\n');
    const event = await Promise.race([pending, new Promise((_, reject) => { timer = setTimeout(() => reject(new Error('no incremental event before producer end: ' + errors)), 5000); })]);
    clearTimeout(timer);
    assert.equal(event.category, 'pending', JSON.stringify(event));
    assert.equal(event.settled, false);
    child.stdin.end(lines.slice(1).join('\n') + '\n');
    assert.equal(await finished, name === 'late' ? 10 : 0, errors);
    const summary = output.trim().split('\n').map(JSON.parse).find(r => r.format === 'filament.monitor-summary/1');
    assert.equal(summary.refused, 0);
    assert.equal(summary.clauses[0].category, name === 'late' ? 'violation' : 'success');
    assert.equal(summary.clauses[0].settled, true);
  } finally {
    clearTimeout(timer);
    child.stdin.destroy();
    child.kill();
  }
}
console.log('both live producers receive a pending event before closing their feeds');
JS
```
