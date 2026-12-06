export default {
  identity: "example/cloud-bills",
  values: { Hour: [0, 2], ReplicaCount: [1, 4] },
  objects: {
    Cluster: {
      fields: { hour: "Hour", replicas: "ReplicaCount" },
      ops: { scale: { params: { count: "ReplicaCount" }, modifies: ["hour", "replicas"] } },
    },
  },
  populations: { clusters: ["Cluster"] },
};
