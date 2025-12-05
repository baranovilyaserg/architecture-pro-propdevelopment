| Роль  | Права роли | Группы пользователей |
| --- | --- | --- |
| privileged-secrets-reader | Чтение секретов во всех неймспейсах (get, list, watch). | Security/PrivilegedOps, PlatformAdmin |
| namespace-viewer | Просмотр ресурсов в назначенных неймспейсах (get, list, watch для pods, svc, deployments, configmaps, events). | Auditors, Support, BusinessViewers |
| cluster-configurator | Управление конфигурацией кластера и приложениями: create/update/patch/delete для deployments, daemonsets, statefulsets, configmaps, secrets (по необходимости), ability to create Role/RoleBinding в назначенных неймспейсах. | DevOps, PlatformEngineers |
| namespace-admin | Полный контроль над конкретным неймспейсом (создание/удаление ресурсов, конфигов, ролей уровня Namespace). | TeamLeads, ServiceOwners |
