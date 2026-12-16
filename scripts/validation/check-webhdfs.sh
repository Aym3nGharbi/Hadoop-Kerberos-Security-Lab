#!/usr/bin/env bash
set -euo pipefail

if [[ $# -ne 4 ]]; then
    printf 'Usage: %s TLS_HOSTNAME PORT TRUST_FILE HDFS_PATH\n' "$0" >&2
    exit 2
fi

host=$1
port=$2
trust_file=$3
hdfs_path=$4
dns_label='[a-zA-Z0-9]([a-zA-Z0-9-]{0,61}[a-zA-Z0-9])?'
host_pattern="^$dns_label(\.$dns_label)*$"
path_pattern='^(/[A-Za-z0-9._~-]+)+$'

if [[ ! $host =~ $host_pattern || ! $port =~ ^[0-9]{1,5}$ ]] ||
   (( 10#$port < 1 || 10#$port > 65535 )) ||
   [[ ! -r $trust_file || ! -f $trust_file || ! $hdfs_path =~ $path_pattern ||
      $hdfs_path/ == */../* || $hdfs_path/ == */./* ]]; then
    printf 'Supply a DNS name, valid port, readable trust file and absolute HDFS file path.\n' >&2
    exit 2
fi

port=$((10#$port))
url="https://$host:$port/webhdfs/v1$hdfs_path?op=GETFILESTATUS"

request() {
    curl --disable --silent --show-error --connect-timeout 5 --max-time 20 \
        --ipv4 --noproxy '*' --proto '=https' --connect-to "$host:$port:127.0.0.1:$port" \
        --cacert "$trust_file" --output /dev/null --write-out '%{http_code}' "$@" "$url"
}

without_ticket=$(request)
printf 'Without authentication: HTTP %s (expected 401)\n' "$without_ticket"
[[ $without_ticket == 401 ]] || exit 1

with_ticket=$(request --negotiate --user :)
printf 'With Kerberos negotiation: HTTP %s (expected 200)\n' "$with_ticket"
[[ $with_ticket == 200 ]]
