export default {
  identity: "example/robot-routes",
  enums: { Cell: ["West", "Junction", "East", "Bay"] },
  objects: {
    Robot: {
      fields: { cell: "Cell", target: "Cell" },
      ops: { move: { params: { destination: "Cell" }, modifies_receiver: ["cell"] } },
    },
  },
  populations: { robots: ["Robot"] },
};
