#!/bin/bash
set -euo pipefail

LAB="${HADOOP_LAB_NAME:-hadoop-autonome}"

echo "===== ATTENTE DES SERVICES ====="

test "$(podman inspect -f '{{.State.Running}}' "$LAB")" = true

PRET=0
for i in $(seq 1 40); do
    if podman exec --user aymen "$LAB" bash -c '
        export KRB5CCNAME=FILE:/tmp/verify_delivery
        kinit -k -t /etc/security/keytabs/aymen.keytab \
          aymen@HADOOP.LAB >/dev/null 2>&1 &&
        timeout 15 hdfs dfs -cat /bank/transactions.csv \
          >/dev/null 2>&1
    ' >/dev/null 2>&1; then
        PRET=1
        break
    fi
    sleep 2
done

if [ "$PRET" -ne 1 ]; then
    echo "ERREUR : services Hadoop non disponibles."
    podman logs "$LAB" --tail 35
    exit 1
fi

echo "===== VALIDATION DU CHIFFREMENT ====="

podman exec -i --user aymen "$LAB" bash <<'CHECK'
set -euo pipefail

export KRB5CCNAME=FILE:/tmp/verify_delivery
trap 'kdestroy >/dev/null 2>&1 || true' EXIT

kinit -k -t /etc/security/keytabs/aymen.keytab \
  aymen@HADOOP.LAB

INFO=$(hdfs crypto -getFileEncryptionInfo \
  -path /bank/transactions.csv)

echo "$INFO" | grep -F 'keyName: banque_aes256'
echo "$INFO" | grep -Fq 'AES/CTR/NoPadding'

HASH=$(hdfs dfs -cat /bank/transactions.csv |
  sha256sum | awk '{print $1}')

ATTENDU="a49c93ac0f1541698f3138b150e500c9c67f3d24f4ecf45d12c75ba03c5006c2"

echo "SHA-256 : $HASH"
test "$HASH" = "$ATTENDU"

echo "===== CONTROLE HTTPS / KERBEROS ====="

URL="https://hadoop-lab:9871/webhdfs/v1/bank/transactions.csv?op=GETFILESTATUS"

A=$(curl --noproxy '*' \
  --resolve hadoop-lab:9871:127.0.0.1 \
  --cacert /etc/security/hadoop-tls/server.crt \
  -sS -o /dev/null -w '%{http_code}' "$URL")

B=$(curl --noproxy '*' \
  --resolve hadoop-lab:9871:127.0.0.1 \
  --cacert /etc/security/hadoop-tls/server.crt \
  --negotiate -u : \
  -sS -o /dev/null -w '%{http_code}' "$URL")

echo "Sans authentification : HTTP $A"
echo "Avec Kerberos : HTTP $B"

test "$A" = 401
test "$B" = 200

echo "===== VERIFICATION SECURITE REUSSIE ====="
CHECK
