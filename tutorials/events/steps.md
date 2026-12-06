---
title: Model events across services
type: tutorial
---

Inspect the event and channel declarations in the parts processing example. From the repository root, run `make tutorial-events-test FSL=/absolute/path/to/fsl`.

## Compile the lossy channel

The source declares an at-most-once channel with a bounded queue that drops its oldest message when full.

```bash
cd examples/parts-saga
"$FSL" compile requests/protocols/roles-and-channels/channels-loss-head.json --format json
```

This checks the channel declaration only. It does not prove that an event reaches every service.

## Delivery behavior is staged

The event delivery claim needs trace behavior exploration. Keep it unpublished until a real holding trace and a real lost-message counterexample both run through FSL. The staged choreography case is run in CI; no delivery result is fabricated.
