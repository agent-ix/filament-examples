export default {
  identity: "example/cell-interlock",
  objects: {
    Cell: {
      fields: { armInside: "Boolean", cycling: "Boolean" },
      ops: {
        enterArm: { returns: "Boolean", modifies: ["armInside"] },
        leaveArm: { returns: "Boolean", modifies: ["armInside"] },
        startCycle: { returns: "Boolean", modifies: ["cycling"] },
        stopCycle: { returns: "Boolean", modifies: ["cycling"] },
      },
    },
  },
  populations: { cells: ["Cell"] },
};
