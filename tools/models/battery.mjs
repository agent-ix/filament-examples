export default {
  identity: "example/site-battery",
  values: { Percent: [0, 100], Power: [0, 1000], Currency: [0, 100000] },
  objects: {
    BatteryStep: {
      fields: {
        stateOfCharge: "Percent",
        minimumStateOfCharge: "Percent",
        chargePower: "Power",
        previousChargePower: "Power",
        rampLimit: "Power",
        energyCost: "Currency",
      },
    },
  },
  populations: { steps: ["BatteryStep"] },
};
