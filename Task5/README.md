# Task5 — Сетевые политики

Артефакты для задания 5:

- `deploy_apps.yaml` — Deployment и Service для 4 сервисов (nginx) в namespace `task5-traffic` с метками `role=`:
  - `front-end`
  - `back-end-api`
  - `admin-front-end`
  - `admin-back-end-api`

- `non-admin-api-allow.yaml` — сетевые политики:
  - `default-deny-all` — deny all ingress/egress в namespace
  - правила, разрешающие трафик только между парами `front-end <-> back-end-api` и `admin-front-end <-> admin-back-end-api`.

1. Применяем ресурсы:

```bash
kubectl apply -f Task5/deploy_apps.yaml
kubectl apply -f Task5/non-admin-api-allow.yaml
```

2. Проверка старта подов:

```bash
kubectl -n task5-traffic get pods
```

3. Проверка связи: зайти в тестовый pod и попытаться достучаться до сервисов по имени (ClusterIP):

```bash
kubectl -n task5-traffic run test-1 --rm -i -t --image=alpine -- sh
# внутри контейнера
/ # wget -qO- --timeout=2 http://front-end-app
/ # wget -qO- --timeout=2 http://back-end-api-app
```

Результат:
- `front-end` может достучаться до `back-end-api` и наоборот;
- `front-end` не может достучаться до `admin-back-end-api` и прочих запрещённых сервисов;
- `admin-front-end` и `admin-back-end-api` могут общаться между собой.

