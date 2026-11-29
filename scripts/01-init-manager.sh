#!/usr/bin/env bash
set -euo pipefail


IP_PRIVADA="$(hostname -I | awk '{print $1}')"

if [ "$(docker info --format '{{.Swarm.LocalNodeState}}')" = "active" ]; then
  echo "Este nodo ya forma parte de un cluster Swarm."
else
  docker swarm init --advertise-addr "$IP_PRIVADA"
fi

echo ""
echo "IP privada del manager: $IP_PRIVADA"
echo ""
echo "Para unir un WORKER, ejecuta en el otro nodo:"
docker swarm join-token worker
echo ""
echo "Para unir otro MANAGER:"
docker swarm join-token manager