---
title: Model events across services
type: tutorial
---

Check timestamped event traces with `make tutorial-events-test FSL=/absolute/path/to/fsl`.

## Compile the lossy channel

The source declares an at-most-once channel with a bounded queue that drops its oldest message when full.

```bash
cd examples/parts-saga
"$FSL" compile requests/protocols/roles-and-channels/channels-loss-head.json --format json
```

This checks the channel declaration. The timestamped monitor cases check a matching invoice within five minutes and refute a trace with no invoice by the deadline.

## Check the observed traces

```bash
"$FSL" monitor requests/monitor-invoice-within-five-minutes.json --input records/invoice-within-five-minutes.jsonl --format json
"$FSL" monitor requests/monitor-invoice-within-five-minutes.json --input records/invoice-no-delivery.jsonl --format json
```

These are recorded event observations. A matching invoice settles within the deadline; a missing invoice produces a counterexample after the trace closes.
