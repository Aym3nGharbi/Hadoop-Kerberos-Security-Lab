#!/bin/bash
set -euo pipefail

LAB="${HADOOP_LAB_NAME:-hadoop-autonome}"

podman container exists "$LAB" || {
    echo "Conteneur absent : $LAB"
    exit 1
}

if [ "$(podman inspect -f '{{.State.Running}}' "$LAB")" = true ]; then
    podman exec --user aymen "$LAB" bash -c '
        export HADOOP_PID_DIR=/run/hadoop-secure-pids
        hdfs --daemon stop datanode
        hdfs --daemon stop namenode
        hadoop --daemon stop kms
    ' || echo "Arret interne partiel ; arret du conteneur."

    podman stop -t 45 "$LAB"
fi

echo "Hadoop arrete : $LAB"
