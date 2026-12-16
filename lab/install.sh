#!/bin/bash
set -euo pipefail

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

LAB="${HADOOP_LAB_NAME:-hadoop-autonome}"
IMAGE="localhost/hadoop-autonome:3.0.0"

V1="$LAB-hdfs"
V2="$LAB-secrets"


AUTO_IP=$(ip -4 route get 192.0.2.1 2>/dev/null |
    awk '{for(i=1;i<NF;i++) if($i=="src"){print $(i+1);exit}}' || true)

case "$AUTO_IP" in
    10.*|192.168.*|172.1[6-9].*|172.2[0-9].*|172.3[01].*)
        ;;
    *)
        AUTO_IP=127.0.0.1
        ;;
esac

BIND_IP="${HADOOP_BIND_IP:-$AUTO_IP}"

NN_PORT="${HADOOP_NN_PORT:-19871}"
DN_PORT="${HADOOP_DN_PORT:-19865}"

echo "===== VERIFICATION DES DEPENDANCES ====="

if ! command -v podman >/dev/null; then
    echo "Podman doit etre installe sur la VM."
    echo "Installation Debian/Kali : sudo apt install podman"
    exit 1
fi

podman info >/dev/null

echo "===== VERIFICATION DE L INTEGRITE ====="

bash "$DIR/verifier-archives.sh"

echo "===== VERIFICATION DES RESSOURCES ====="

if podman container exists "$LAB"; then
    echo "Laboratoire deja existant : $LAB"
    echo "Utiliser bash start.sh"
    exit 1
fi

for V in "$V1" "$V2"; do
    if podman volume exists "$V"; then
        echo "Volume deja existant : $V"
        echo "Arret pour proteger les donnees existantes."
        exit 1
    fi
done

echo "===== IMPORTATION DE HADOOP ====="

podman load -i "$DIR/hadoop-autonome-3.0.0.tar.gz"

echo "===== CREATION DES VOLUMES ====="

podman volume create "$V1"
podman volume create "$V2"

echo "===== GENERATION AUTOMATIQUE DES SECRETS ====="

podman run --rm \
    --hostname hadoop-lab \
    --network none \
    --user root \
    -e HADOOP_PUBLIC_HOST="$BIND_IP" \
    -v "$V2:/run/hadoop-private:nocopy" \
    --entrypoint /bin/bash \
    "$IMAGE" \
    /usr/local/sbin/init-secrets.sh

echo "===== CREATION DU CONTENEUR ====="

podman create \
    --name "$LAB" \
    --hostname hadoop-lab \
    --add-host hadoop-lab:127.0.0.1 \
    -e HADOOP_PUBLIC_HOST=hadoop-lab \
    -p "$BIND_IP:$NN_PORT:9871" \
    -p "$BIND_IP:$DN_PORT:9865" \
    -v "$V1:/data:nocopy" \
    -v "$V2:/run/hadoop-private:nocopy" \
    "$IMAGE"

echo "===== INSTALLATION AUTONOME REUSSIE ====="

echo "Conteneur : $LAB"
echo "NameNode HTTPS : $BIND_IP:$NN_PORT"
echo "DataNode HTTPS : $BIND_IP:$DN_PORT"
echo "Executer maintenant : bash start.sh"
