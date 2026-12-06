---
title: Model events across services
type: tutorial
---

Check a timestamped saved-order event stream with `make tutorial-events-test FSL=/absolute/path/to/fsl`.

## Compile the lossy channel

The source declares an at-most-once channel with a bounded queue that drops its oldest message when full.

```bash
cd examples/parts-saga
"$FSL" compile requests/protocols/roles-and-channels/channels-loss-head.json --format json
```

This checks the channel declaration. The timestamped monitor cases check observed invoice delivery within the five-minute window and refute a trace whose invoice is missing at the deadline.

## Check the observed traces

```bash
"$FSL" monitor requests/monitor-invoice-within-five-minutes.json --input records/invoice-within-five-minutes.jsonl --format json
"$FSL" monitor requests/monitor-invoice-within-five-minutes.json --input records/invoice-missed-after-five-minutes.jsonl --format json
```

These are recorded event observations. A holding trace settles within the deadline; a missed invoice produces a counterexample after the trace closes.
