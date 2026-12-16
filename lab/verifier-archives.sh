#!/bin/bash
set -euo pipefail

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$DIR"

sha256sum -c SHA256SUMS

echo "===== INTEGRITE DU LIVRABLE VALIDEE ====="
