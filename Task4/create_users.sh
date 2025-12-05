#!/usr/bin/env bash
set -euo pipefail

OUT_DIR="./kubeconfigs"
mkdir -p "$OUT_DIR"

NS_SALES="org-sales"
NS_OPS="org-ops"

kubectl create namespace "$NS_SALES" >/dev/null 2>&1 || true
kubectl create namespace "$NS_OPS" >/dev/null 2>&1 || true

USERS=("viewer-user:$NS_SALES" "operator-user:$NS_OPS" "privileged-user:$NS_OPS")

CLUSTER_NAME=$(kubectl config view --minify -o jsonpath='{.clusters[0].name}')
SERVER=$(kubectl config view --minify -o jsonpath='{.clusters[0].cluster.server}')
CA_DATA=$(kubectl config view --raw -o jsonpath='{.clusters[0].cluster.certificate-authority-data}')
echo "$CA_DATA" | base64 --decode > "$OUT_DIR/ca.crt"

for entry in "${USERS[@]}"; do
  SA=${entry%%:*}
  NS=${entry##*:}
  echo "Creating serviceaccount $SA in namespace $NS..."
  kubectl create serviceaccount "$SA" -n "$NS" >/dev/null 2>&1 || true

  sleep 1
  SECRET_NAME=$(kubectl get sa "$SA" -n "$NS" -o jsonpath='{.secrets[0].name}')
    # Попытка получить токен через TokenRequest (kubectl create token) — поддерживается в kubectl >= 1.24
    if TOKEN=$(kubectl create token "$SA" -n "$NS" 2>/dev/null); then
      echo "  token obtained via 'kubectl create token'"
    else
      # Фоллбек: старый подход — читать секрет, созданный контроллером (в старых кластерах)
      sleep 1
      SECRET_NAME=$(kubectl get sa "$SA" -n "$NS" -o jsonpath='{.secrets[0].name}' 2>/dev/null || true)
      if [ -n "$SECRET_NAME" ]; then
        TOKEN=$(kubectl get secret "$SECRET_NAME" -n "$NS" -o go-template='{{index .data "token" | base64decode}}')
        echo "  token obtained from serviceaccount secret: $SECRET_NAME"
      else
        echo "ERROR: could not obtain token for $SA. 'kubectl create token' failed and no secret found for the serviceaccount."
        echo "Possible reasons: Kubernetes version uses projected ServiceAccount tokens and does not auto-create secrets."
        echo "Workarounds: ensure kubectl >=1.24 and run 'kubectl create token $SA -n $NS', or enable TokenRequest controller."
        exit 1
      fi
    fi

  KUBECONFIG_PATH="$OUT_DIR/${SA}.kubeconfig"
  echo "Generating kubeconfig for $SA -> $KUBECONFIG_PATH"

  kubectl config --kubeconfig="$KUBECONFIG_PATH" set-cluster "$CLUSTER_NAME" \
    --server="$SERVER" --certificate-authority="$OUT_DIR/ca.crt" --embed-certs=true >/dev/null

  kubectl config --kubeconfig="$KUBECONFIG_PATH" set-credentials "$SA" --token="$TOKEN" >/dev/null
  kubectl config --kubeconfig="$KUBECONFIG_PATH" set-context "${SA}-context" --cluster="$CLUSTER_NAME" --user="$SA" --namespace="$NS" >/dev/null
  kubectl config --kubeconfig="$KUBECONFIG_PATH" use-context "${SA}-context" >/dev/null

  echo "  kubeconfig: $KUBECONFIG_PATH"
done