---
title: Model events across services
type: tutorial
---

Check a timestamped event stream scoped to one order with `make tutorial-events-test FSL=/absolute/path/to/fsl`. Each observation carries the target order id and the id on the invoice event.

## Compile the lossy channel

The source declares an at-most-once channel with a bounded queue that drops its oldest message when full.

```bash
cd examples/parts-saga
"$FSL" compile requests/protocols/roles-and-channels/channels-loss-head.json --format json
```

This checks the channel declaration. The timestamped monitor cases check invoice delivery for the scoped order within the five-minute window and refute a trace where a different order is invoiced instead.

## Check the observed traces

```bash
"$FSL" monitor requests/monitor-invoice-within-five-minutes.json --input records/invoice-within-five-minutes.jsonl --format json
"$FSL" monitor requests/monitor-invoice-within-five-minutes.json --input records/invoice-missed-after-five-minutes.jsonl --format json
```

These are recorded event observations. A matching invoice settles within the deadline; another order's invoice does not satisfy the claim and produces a counterexample after the trace closes.
