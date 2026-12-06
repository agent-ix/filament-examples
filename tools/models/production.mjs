export default {
  identity: "example/production-schedule",
  values: { Hour: [0, 48] },
  objects: {
    Job: {
      fields: {
        startHour: "Hour",
        endHour: "Hour",
        maintenanceStartHour: "Hour",
        maintenanceEndHour: "Hour",
      },
    },
  },
  populations: { jobs: ["Job"] },
};
