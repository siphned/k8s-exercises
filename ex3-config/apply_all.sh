#!/usr/bin/env bash
set -euo pipefail

script_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" &>/dev/null && pwd)

kubectl apply -f "$script_dir/namespace.yaml"
kubectl apply -f "$script_dir/configmap.yaml"
kubectl apply -f "$script_dir/deployment.yaml"
kubectl apply -f "$script_dir/service.yaml"

kubectl rollout status deployment/ex3-deploy \
    -n ex3 \
    --timeout=60s

echo "All resources applied successfully."
