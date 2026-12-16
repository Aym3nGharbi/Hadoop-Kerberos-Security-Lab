#!/bin/bash
set -euo pipefail

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
LAB="${HADOOP_LAB_NAME:-hadoop-autonome}"

if ! podman container exists "$LAB"; then
    echo "Executer d abord bash install.sh"
    exit 1
fi

if [ "$(podman inspect -f '{{.State.Running}}' "$LAB")" != true ]; then
    podman start "$LAB"
fi

echo "===== ATTENTE DE HADOOP ====="

READY=0

for i in $(seq 1 150); do

    if [ "$(podman inspect -f '{{.State.Running}}' "$LAB")" != true ]; then
        podman logs "$LAB" --tail 60
        exit 1
    fi

    if podman exec --user root "$LAB" \
        test -f /data/.autonome-initialized; then
        READY=1
        break
    fi

    sleep 2
done

if [ "$READY" -ne 1 ]; then
    podman logs "$LAB" --tail 60
    exit 1
fi

bash "$DIR/verify.sh"

echo "===== HADOOP SECURISE PRET ====="
