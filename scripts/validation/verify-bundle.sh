#!/usr/bin/env bash
set -euo pipefail
export LC_ALL=C

if [[ $# -ne 1 ]]; then
    printf 'Usage: %s BUNDLE_DIRECTORY\n' "$0" >&2
    exit 2
fi

cd -- "$1"
if [[ ! -f SHA256SUMS || -L SHA256SUMS ]]; then
    printf 'A regular SHA256SUMS file is required in the bundle directory.\n' >&2
    exit 1
fi

declare -A entries=()
entry_pattern='^([[:xdigit:]]{64})[ ]([ ]|\*)([A-Za-z0-9._-]+)$'
while IFS= read -r line || [[ -n $line ]]; do
    line=${line%$'\r'}
    if [[ ! $line =~ $entry_pattern ]]; then
        printf 'Malformed SHA-256 manifest entry.\n' >&2
        exit 1
    fi

    name=${BASH_REMATCH[3]}
    case $name in
        hadoop-autonome-3.0.0.tar.gz|install.sh|start.sh|stop.sh|verify.sh|verifier-archives.sh|README.txt) ;;
        *)
            printf 'Unexpected file in the SHA-256 manifest.\n' >&2
            exit 1
            ;;
    esac

    if [[ -n ${entries[$name]+present} || ! -f $name || -L $name ]]; then
        printf 'Duplicate manifest entry or missing regular file for %s.\n' "$name" >&2
        exit 1
    fi
    entries[$name]=$line
done < SHA256SUMS

if (( ${#entries[@]} != 7 )); then
    printf 'The manifest must contain all seven original bundle files.\n' >&2
    exit 1
fi

printf '%s\n' "${entries[@]}" | sha256sum --check --strict
