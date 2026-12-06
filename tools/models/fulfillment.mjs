export default {
  identity: "example/cold-chain-fulfillment",
  values: { Minute: [0, 1440] },
  objects: {
    Shipment: {
      fields: {
        coldWaitMinutes: "Minute",
        maximumColdWaitMinutes: "Minute",
        truckDepartureMinute: "Minute",
        truckCutoffMinute: "Minute",
      },
    },
  },
  populations: { shipments: ["Shipment"] },
};
