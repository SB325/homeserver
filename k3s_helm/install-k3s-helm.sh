#!/usr/bin/env bash
set -euo pipefail

echo "=== 1. Installing K3s ==="
# If using an ingress controller other than Traefik that comes with k3s:
# curl -sfL https://get.k3s.io | INSTALL_K3S_EXEC="server --disable=traefik --write-kubeconfig-mode=644" sh -
curl -sfL https://get.k3s.io | sh -s - --write-kubeconfig-mode=644

echo "=== 2. Configuring kubeconfig for current user ==="
mkdir -p "${HOME}/.kube"
sudo cp /etc/rancher/k3s/k3s.yaml "${HOME}/.kube/config"
sudo chown "$(id -u):$(id -g)" "${HOME}/.kube/config"
chmod 600 "${HOME}/.kube/config"

echo "=== 3. Waiting for K3s node to become Ready ==="
k3s kubectl wait --for=condition=Ready node --all --timeout=180s

echo "=== 4. Installing Helm ==="
curl -fsSL -o /tmp/get_helm.sh https://raw.githubusercontent.com/helm/helm/main/scripts/get-helm-4
chmod 700 /tmp/get_helm.sh
/tmp/get_helm.sh
rm -f /tmp/get_helm.sh

echo "=== 5. Verification ==="
kubectl get nodes -o wide
helm version