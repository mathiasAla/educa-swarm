#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")/.."

if [ ! -f .env ]; then
  echo "Falta el archivo .env. Copia .env.example como .env y cambia la clave."
  exit 1
fi

set -a
source .env
set +a

docker stack deploy --with-registry-auth -c docker-stack.yml educa

echo ""
docker stack services educa