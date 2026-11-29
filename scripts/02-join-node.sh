#!/usr/bin/env bash
set -euo pipefail

if [ "$#" -ne 2 ]; then
  echo "Uso: sudo bash scripts/02-join-node.sh <TOKEN> <IP_PRIVADA_DEL_MANAGER>"
  exit 1
fi

docker swarm join --token "$1" "$2:2377"