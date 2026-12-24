export default {
  identity: "example/turbine",
  values: { Rpm: [0, 65535] },
  objects: {
    Turbine: { fields: { rpm: "Rpm", braking: "Boolean" } },
  },
  populations: { turbines: ["Turbine"] },
};
