# Задание 7 — PodSecurity / Gatekeeper

Содержит набор артефактов для проверки политики безопасности контейнеров и демонстрации работы OPA Gatekeeper + PodSecurity Admission.

Структура и назначение файлов:

- `01-create-namespace.yaml` — namespace `audit-zone` с метками PodSecurity=restricted.
- `insecure-manifests/` — три примера небезопасных pod'ов, которые должны быть отклонены:
  - `01-privileged-pod.yaml` — privileged: true
  - `02-hostpath-pod.yaml` — использует hostPath
  - `03-root-user-pod.yaml` — запускается как root (UID 0)
- `secure-manifests/` — исправленные манифесты, соответствующие требованиям restricted:
  - `01-secure.yaml`, `02-secure.yaml`, `03-secure.yaml`
- `gatekeeper/constraint-templates/` — ConstraintTemplate для трёх правил (privileged, hostPath, runAsNonRoot)
- `gatekeeper/constraints/` — соответствующие Constraint объекты, применённые к namespace `audit-zone`
- `verify/verify-admission.sh` — проверка `--dry-run=server` для insecure/secure manifests
- `verify/validate-security.sh` — попытки apply (ручная валидация)
- `audit-policy.yaml` — пример policy для включения аудита на pod/изменения

Старт:
1. Установить Gatekeeper в кластер.
2. Создать namespace и применить ConstraintTemplate'ы и Constraints из `gatekeeper/`:

```bash
kubectl apply -f Task7/01-create-namespace.yaml
# Загрузка шаблонов и ограничений Gatekeeper (после установки Gatekeeper)
kubectl apply -f Task7/gatekeeper/constraint-templates/
kubectl apply -f Task7/gatekeeper/constraints/
```

3. Попробовать проверить манифесты (dry-run):

```bash
chmod +x Task7/verify/verify-admission.sh
cd Task7/verify && ./verify-admission.sh
```
