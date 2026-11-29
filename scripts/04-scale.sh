#!/usr/bin/env bash
set -euo pipefail

if [ "$#" -ne 2 ]; then
  echo "Uso: sudo bash scripts/04-scale.sh <servicio> <replicas>"
  exit 1
fi

docker service scale "educa_$1=$2"
echo ""
docker stack services educa