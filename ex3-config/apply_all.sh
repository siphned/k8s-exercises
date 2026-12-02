#!/usr/bin/env bash
set -euo pipefail

script_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" &>/dev/null && pwd)
secret_file=${SECRET_FILE:-"$script_dir/secret.yaml"}

kubectl apply -f "$script_dir/namespace.yaml"
kubectl apply -f "$script_dir/configmap.yaml"

if [[ ! -f "$secret_file" ]]; then
    echo "Missing Secret manifest: $secret_file" >&2
    echo "Copy secret.example.yaml to secret.yaml, replace the placeholder, and retry." >&2
    exit 1
fi

kubectl apply -f "$secret_file"
kubectl apply -f "$script_dir/service.yaml"
kubectl apply -f "$script_dir/deployment.yaml"

kubectl rollout status deployment/ex3-deploy \
    -n ex3 \
    --timeout=60s

echo "All resources applied successfully."
