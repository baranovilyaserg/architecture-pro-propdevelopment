#!/usr/bin/env bash
set -euo pipefail

# validate-security.sh
# Быстрая валидация: пытается применить insecure manifests (expect fail) и secure manifests (expect apply)

NS=audit-zone

echo "Применяем безопасные манифесты (secure-manifests):"
kubectl apply -f ../secure-manifests -n $NS || true

echo "Пытаемся применить небезопасные манифесты (insecure-manifests) — ожидаем отказ:" 
kubectl apply -f ../insecure-manifests -n $NS || true

echo "Список pod'ов в $NS:"
kubectl -n $NS get pods -o wide || true
