#!/usr/bin/env bash
set -euo pipefail

# verify-admission.sh
# Проверяет, что небезопасные манифесты отклоняются (dry-run server) и безопасные проходят.

NS=audit-zone

echo "Создаём namespace (если отсутствует)"
kubectl apply -f ../01-create-namespace.yaml

echo "Проверка insecure manifests (ожидаем отказ от admission controller):"
for f in ../insecure-manifests/*.yaml; do
  echo "-- проверяем $f --"
  if kubectl apply -f "$f" -n $NS --dry-run=server 2>&1 | tee /dev/stderr | grep -iq 'denied\|forbidden\|rejected'; then
    echo "  -> манифест $f отклонён (ожидаемо)"
  else
    echo "  -> ВНИМАНИЕ: $f прошёл проверку — policy не действует"
  fi
done

echo "Проверка secure manifests (ожидаем успех):"
for f in ../secure-manifests/*.yaml; do
  echo "-- проверяем $f --"
  if kubectl apply -f "$f" -n $NS --dry-run=server 2>&1 | tee /dev/stderr | grep -iq 'denied\|forbidden\|rejected'; then
    echo "  -> ВНИМАНИЕ: безопасный манифест $f отклонён"
  else
    echo "  -> OK: $f прошёл валидацию"
  fi
done

echo "Проверка завершена"
