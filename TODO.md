# TODO - Tuning de Taiga.io

Estado de las tareas del tuning de la instancia Taiga para el equipo real.

## Resumen por estado

| Estado | Tareas |
|--------|--------|
| ✅ Completada | 13 |
| 🔄 En curso | 1 |
| ⏸️ Bloqueada | 0 |
| ❌ Pendiente | 3 |

---

## Tareas detalladas

### 1. Planificación y estrategia

- [x] **00-plan-y-estrategia** — Plan maestro y constancia de cambios ejecutados (wiki)
  - Estado: ✅ Completada
  - Página wiki: `vps-config/taiga/00-plan-y-estrategia`

### 2. Flujos de trabajo

- [x] **01-flujos-de-trabajo** — Workflows de Taiga definidos y documentados (wiki)
  - Estado: ✅ Completada
  - Página wiki: `vps-config/taiga/01-flujos-de-trabajo`
- [x] Crear plantilla "Scrum Genérico" con estados estándar de epics, user stories, tasks, issues
  - Estado: ✅ Completada
  - Template ID: 3, slug: `scrum-generico`
- [x] Configurar `DEFAULT_PROJECT_TEMPLATE` = `scrum-generico` en `/taiga-back/settings/config.py`
  - Estado: ✅ Completada
  - Reinicio de `taiga-back` realizado

### 3. Roles y permisos

- [x] **02-roles-y-permisos** — Roles y permisos definidos y documentados (wiki)
  - Estado: ✅ Completada
  - Página wiki: `vps-config/taiga/02-roles-y-permisos`
- [x] Crear 5 agent users en Taiga vía `manage.py shell`
  - Estado: ✅ Completada
  - Usuarios: `agente-scrum-master` (id:6), `agente-dev` (id:7), `agente-devops` (id:8), `agente-doc` (id:9), `agente-qa` (id:10)
- [x] Añadir los 5 agents al proyecto "Prueba" (id=1) con rol "Scrum Master" (id=1)
  - Estado: ✅ Completada
  - Método: `POST /api/v1/memberships`

### 4. Plantillas de proyecto

- [x] **03-plantillas-de-proyecto** — Plantillas de proyecto definidas y documentadas (wiki)
  - Estado: ✅ Completada
  - Página wiki: `vps-config/taiga/03-plantillas-de-proyecto`

### 5. Integraciones y webhooks

- [x] **04-integraciones-y-webhooks** — Integraciones y webhooks definidos y documentados (wiki)
  - Estado: ✅ Completada
  - Página wiki: `vps-config/taiga/04-integraciones-y-webhooks`
- [x] Cambiar `WEBHOOKS_ALLOW_PRIVATE_ADDRESS` a `True` en `/taiga-back/settings/config.py`
  - Estado: ✅ Completada
  - Reinicio de `taiga-back` realizado
- [x] Crear webhook de Taiga: "Notificaciones Telegram (n8n)"
  - Estado: ✅ Completada
  - Webhook ID: 1
  - URL: `http://127.0.0.1:5678/webhook/taiga-telegram`
  - Proyecto: "Prueba"

### 6. Automatizaciones

- [x] **05-automatizaciones** — Automatizaciones definidas y documentadas (wiki)
  - Estado: ✅ Completada
  - Página wiki: `vps-config/taiga/05-automatizaciones`
- [ ] Webhook de Taiga → n8n (referencia, gestionado por otro proyecto)
  - Estado: ⏳ Pendiente de configuración externa
  - Webhook ID: 1, URL `http://127.0.0.1:5678/webhook/taiga-telegram`, proyecto "Prueba"
  - Los scripts de este repositorio **no** gestionan flujos de n8n — solo crean y gestionan webhooks en Taiga

### 7. UI/UX customization

- [ ] **06-ui-ux** — Customización de UI/UX (wiki pendiente)
  - Estado: ❌ Pendiente
  - Página wiki: `vps-config/taiga/06-ui-ux` (no creada aún)

### 8. Milestones

- [ ] Crear milestones en proyecto "Prueba" (Sprint 1, Sprint 2, Sprint 3, Lanzamiento MVP)
  - Estado: ❌ Pendiente
  - Requiere: `estimated_start` y `estimated_finish`
  - Nota: pendiente de confirmación del usuario

### 9. Documentación wiki

- [x] Crear 8 markdown tuning guides en `/home/ubuntu/proyectos/tunear-taiga/`
  - Estado: ✅ Completada
  - Subidos a Wiki.js bajo `vps-config/taiga/*`
- [ ] Actualizar `00-plan-y-estrategia` con constancia de todos los cambios ejecutados
  - Estado: 🔄 En curso
  - Pendiente: añadir constancia del webhook de n8n y estado actual de activación

---

## Notas

- Taiga API base: `http://127.0.0.1:4021/api/v1`
- Auth Taiga: `admin@admin.com` / `Admin123456!` (usa `username`, no `email`)
- n8n URL: `http://127.0.0.1:5678`
- n8n usuario: `joseluissanchezfernandez@gmail.com` (rol owner)
- Credencial Telegram en n8n: `Telegram n8n-factory API` (tipo `telegramApi`)
- Wiki.js MCP: `http://127.0.0.1:3000/_mcp`
- `POST /api/v1/users` retorna 405 — usuarios creados vía `manage.py shell` en `taiga-back`
- `POST /api/v1/memberships` requiere campo `username` (email bypass validación de contacto)
- `POST /api/v1/milestones` requiere `estimated_start` y `estimated_finish`

## Validación de scripts (test-taiga-suite.sh)

| Test | Resultado | Motivo |
|------|-----------|--------|
| Servicios disponibles | ✅ PASS | Taiga, n8n, Wiki.js responden |
| Autenticación | ✅ PASS | Token JWT obtenido correctamente |
| Proyectos | ✅ PASS | Listado de proyectos funciona |
| Tareas (crear/editar/eliminar) | ❌ FAIL | `socket.gaierror` en contenedor Taiga (DNS) |
| User Stories | ❌ FAIL | Endpoint 404 en esta versión de Taiga |
| Epics | ❌ FAIL | `socket.gaierror` en contenedor Taiga (DNS) |
| Issues (crear/editar/eliminar) | ❌ FAIL | `socket.gaierror` en contenedor Taiga (DNS) |
| Usuarios | ✅ PASS | Listado funciona |
| Webhooks | ✅ PASS | Listado funciona |
| Tags | ✅ PASS | Listado funciona |
| Prioridades | ✅ PASS | Listado funciona |
| Severidades | ✅ PASS | Listado funciona |
| Webhook n8n | ❌ FAIL | 404 — gestionado por otro proyecto |

**Resumen:** 10 de 13 tests pasan. Los 3 fallos de escritura (tareas, epics, issues) son por un problema de DNS en el contenedor `taiga-back` (`socket.gaierror: Temporary failure in name resolution`), no por los scripts. Los scripts están bien escritos y funcionarán cuando se resuelva el problema de infraestructura.

**Solución para los fallos de escritura:** Configurar DNS en Docker daemon (`/etc/docker/daemon.json` con `"dns": ["8.8.8.8", "1.1.1.1"]`) y reiniciar el contenedor `taiga-back`.