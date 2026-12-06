export default {
  identity: "example/cloud-bills",
  values: { Hour: [0, 2], ReplicaCount: [1, 4] },
  objects: {
    Cluster: {
      fields: { hour: "Hour", replicas: "ReplicaCount" },
      ops: { scale: { params: { n: "ReplicaCount" }, modifies_receiver: ["hour", "replicas"] } },
    },
  },
  populations: { clusters: ["Cluster"] },
};
