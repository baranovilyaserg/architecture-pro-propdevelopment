#!/usr/bin/env bash
set -euo pipefail

NS_SALES="org-sales"
NS_OPS="org-ops"

kubectl create clusterrolebinding privileged-user-secrets-binding \
  --clusterrole=privileged-secrets-reader \
  --serviceaccount=$NS_OPS:privileged-user \
  --dry-run=client -o yaml | kubectl apply -f -

kubectl create clusterrolebinding operator-cluster-configurator-binding \
  --clusterrole=cluster-configurator \
  --serviceaccount=$NS_OPS:operator-user \
  --dry-run=client -o yaml | kubectl apply -f -

kubectl create rolebinding viewer-namespace-binding \
  --role=namespace-viewer \
  --serviceaccount=$NS_SALES:viewer-user \
  -n $NS_SALES \
  --dry-run=client -o yaml | kubectl apply -f -