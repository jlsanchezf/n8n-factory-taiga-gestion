# 📘 HOWTO - Taiga Gestión

Guía completa de operación, administración y automatización de la instancia Taiga para el equipo real.

---

## 1. Resumen del entorno

| Campo | Valor |
|-------|-------|
| Taiga API | `http://127.0.0.1:4021/api/v1` |
| Taiga Front | `http://127.0.0.1:4022` |
| PostgreSQL Taiga | `127.0.0.1:4020` |
| Usuario admin | `admin@admin.com` / `Admin123456!` |
| Proyecto piloto | "Prueba" (id: 1) |
| Plantilla por defecto | `scrum-generico` (id: 3) |
| n8n (webhooks) | `http://127.0.0.1:5678` |
| Webhook Telegram | `http://127.0.0.1:5678/webhook/taiga-telegram` |

---

## 2. Estructura de carpetas en el VPS

```
taiga-back/
├── docker-compose.yml     ← configuración de contenedores Docker
├── media/                 ← archivos multimedia subidos a Taiga
├── static/                ← archivos estáticos de Taiga
├── patch/
│   ├── events.py          ← parche: desactivar eventos de RabbitMQ
│   └── rabbitmq.py        ← parche: desactivar eventos de RabbitMQ
└── patch-webhooks/
    └── tasks.py           ← parche: manejar objetos None en webhooks

/home/ubuntu/proyectos/tunear-taiga/
├── README.md                      ← plan maestro del proyecto
├── CONSUMO-VPS.md                 ← consumo de recursos del VPS
├── TODO.md                        ← lista de tareas con estados
├── HOWTO-TAIGA.md                 ← este documento
├── n8n-workflow-taiga-telegram.json ← definición del workflow n8n
└── scripts/
    ├── .gitignore                 ← excluye credenciales y tokens
    ├── taiga-config.env.example   ← plantilla de configuración
    ├── taiga-lib.sh               ← librería compartida (auth, API, helpers JSON)
    ├── taiga-auth.sh              ← autenticación contra Taiga API
    ├── taiga-tasks.sh             ← gestión de tareas (create/list/get/update/assign/status/comment/tag-add/priority/severity/delete)
    ├── taiga-user-stories.sh      ← gestión de user stories
    ├── taiga-epics.sh             ← gestión de epics
    ├── taiga-issues.sh            ← gestión de issues
    ├── taiga-users.sh             ← gestión de usuarios y membresías
    ├── taiga-webhooks.sh          ← gestión de webhooks
    ├── taiga-projects.sh          ← gestión de proyectos, milestones y versiones
    ├── taiga-tags.sh              ← gestión de etiquetas/tags
    ├── taiga-priorities.sh        ← gestión de prioridades
    ├── taiga-severities.sh        ← gestión de severidades
    └── test-taiga-suite.sh        ← suite de tests de validación
```

---

## 3. Scripts de gestión de Taiga

Todos los scripts viven en `/home/ubuntu/proyectos/tunear-taiga/scripts/` y están listos para usarse tras autenticación.

### 3.1 Paso 1: Configurar credenciales

Copia el archivo de ejemplo y edita con tus credenciales:

```bash
cd /home/ubuntu/proyectos/tunear-taiga/scripts
cp taiga-config.env.example taiga-config.env
```

Edita `taiga-config.env` con:
- `TAIGA_USERNAME=admin@admin.com`
- `TAIGA_PASSWORD=Admin123456!`
- `TAIGA_PROJECT_ID=1`

> **Importante:** Nunca subas `taiga-config.env` a control de versión. El archivo `.gitignore` ya lo excluye.

---

### 3.2 Paso 2: Autenticar

```bash
./taiga-auth.sh
```

Esto obtiene el `auth_token` de Taiga y lo guarda en `/tmp/taiga-token.txt` (permisos 600). Todos los demás scripts leen automáticamente este token.

---

### 3.3 Paso 3: Operaciones de gestión

#### 3.3.1 Tareas (taiga-tasks.sh)

El script más completo. Permite crear, listar, obtener, actualizar, asignar, cambiar estado, comentar, añadir tags, prioridad, severidad y eliminar tareas.

```bash
# Crear una tarea
./taiga-tasks.sh create "Implementar login" "Descripción de la tarea" "" 1

# Listar tareas del proyecto 1
./taiga-tasks.sh list 1

# Obtener detalles de una tarea
./taiga-tasks.sh get 75

# Actualizar un campo
./taiga-tasks.sh update 75 subject "Nuevo título"

# Asignar a un usuario
./taiga-tasks.sh assign 75 7

# Cambiar estado
./taiga-tasks.sh status 75 3

# Añadir comentario
./taiga-tasks.sh comment 75 "Comentario de prueba"

# Añadir tag
./taiga-tasks.sh tag-add 75 urgente

# Cambiar prioridad
./taiga-tasks.sh priority 75 2

# Cambiar severidad
./taiga-tasks.sh severity 75 2

# Eliminar tarea
./taiga-tasks.sh delete 75
```

#### 3.3.2 User Stories (taiga-user-stories.sh)

```bash
./taiga-user-stories.sh create "Historia de usuario" "Descripción" 1
./taiga-user-stories.sh list 1
./taiga-user-stories.sh get <id>
./taiga-user-stories.sh update <id> <campo> <valor>
./taiga-user-stories.sh assign <id> <user_id>
./taiga-user-stories.sh status <id> <status_id>
./taiga-user-stories.sh comment <id> <texto>
./taiga-user-stories.sh priority <id> <prioridad_id>
./taiga-user-stories.sh severity <id> <severidad_id>
./taiga-user-stories.sh delete <id>
```

#### 3.3.3 Epics (taiga-epics.sh)

```bash
./taiga-epics.sh create "Epic principal" "Descripción del epic" 1
./taiga-epics.sh list 1
./taiga-epics.sh get <id>
./taiga-epics.sh update <id> <campo> <valor>
./taiga-epics.sh status <id> <status_id>
./taiga-epics.sh delete <id>
```

#### 3.3.4 Issues (taiga-issues.sh)

```bash
./taiga-issues.sh create "Issue de ejemplo" "Descripción" 1
./taiga-issues.sh list 1
./taiga-issues.sh get <id>
./taiga-issues.sh update <id> <campo> <valor>
./taiga-issues.sh assign <id> <user_id>
./taiga-issues.sh status <id> <status_id>
./taiga-issues.sh comment <id> <texto>
./taiga-issues.sh priority <id> <prioridad_id>
./taiga-issues.sh severity <id> <severidad_id>
./taiga-issues.sh delete <id>
```

#### 3.3.5 Usuarios y membresías (taiga-users.sh)

```bash
# Listar usuarios
./taiga-users.sh list

# Obtener usuario
./taiga-users.sh get <user_id>

# Añadir usuario a proyecto (membresía)
./taiga-users.sh add-membership <user_id> <project_id> [role_id]

# Listar membresías de un proyecto
./taiga-users.sh list-memberships 1

# Crear usuario vía Django shell (POST /users retorna 405)
./taiga-users.sh create-shell <username> <email> <password> [first_name] [last_name]
```

> **Nota:** `POST /api/v1/users` retorna 405 NotSupported en Taiga. Los usuarios deben crearse vía `manage.py shell` dentro del contenedor `taiga-back`.

#### 3.3.6 Webhooks (taiga-webhooks.sh)

```bash
# Crear webhook
./taiga-webhooks.sh create "Notificaciones" "http://127.0.0.1:5678/webhook/taiga-telegram" 1

# Listar webhooks
./taiga-webhooks.sh list 1

# Obtener webhook
./taiga-webhooks.sh get <webhook_id>

# Eliminar webhook
./taiga-webhooks.sh delete <webhook_id>

# Probar webhook
./taiga-webhooks.sh test <url> [payload_json]
```

#### 3.3.7 Proyectos, milestones y versiones (taiga-projects.sh)

```bash
# Crear proyecto
./taiga-projects.sh create "Nuevo Proyecto" "Descripción" slug-proyecto

# Listar proyectos
./taiga-projects.sh list

# Obtener proyecto
./taiga-projects.sh get <id>

# Actualizar proyecto
./taiga-projects.sh update <id> <campo> <valor>

# Crear milestone
./taiga-projects.sh milestone-create "Sprint 1" 1 "2026-01-01" "2026-01-15"

# Listar milestones
./taiga-projects.sh milestone-list 1

# Crear versión
./taiga-projects.sh version-create "v1.0" 1 "Primera versión"

# Listar versiones
./taiga-projects.sh version-list 1
```

#### 3.3.8 Tags, prioridades y severidades

```bash
# Tags
./taiga-tags.sh create "urgente" 1
./taiga-tags.sh list 1
./taiga-tags.sh get <id>
./taiga-tags.sh delete <id>

# Prioridades
./taiga-priorities.sh create "Alta" "#FF0000" 1
./taiga-priorities.sh list 1
./taiga-priorities.sh get <id>
./taiga-priorities.sh delete <id>

# Severidades
./taiga-severities.sh create "Crítica" "#FF0000" 1
./taiga-severities.sh list 1
./taiga-severities.sh get <id>
./taiga-severities.sh delete <id>
```

---

## 3.4 Suite de pruebas (test-taiga-suite.sh)

El script `test-taiga-suite.sh` ejecuta 13 pruebas automáticas para validar que todo funciona correctamente:

```bash
./test-taiga-suite.sh
```

Tests incluidos:
1. Servicios disponibles (Taiga API, n8n, Wiki.js)
2. Autenticación contra Taiga API
3. Listar proyectos
4. Tareas (CRUD completo)
5. User Stories
6. Epics
7. Issues
8. Usuarios
9. Webhooks
10. Tags
11. Prioridades
12. Severidades
13. Webhook n8n

---

## 4. Problemas conocidos y soluciones

### 4.1 DNS en contenedor Taiga-back

**Síntoma:** Al crear, modificar o eliminar tareas, user stories, epics o issues, el servidor Taiga devuelve `Server application error` (HTTP 500) con el error:

```
socket.gaierror: [Errno -3] Temporary failure in name resolution
```

**Causa:** El contenedor `taiga-back` no puede resolver nombres de dominio externos (problema de configuración DNS/Docker del VPS).

**Solución aplicada:** Configurar DNS en el daemon de Docker:

```bash
echo '{"dns": ["8.8.8.8", "1.1.1.1"]}' | sudo tee /etc/docker/daemon.json
sudo systemctl restart docker
docker compose -f /opt/apps/taiga/docker-compose.yml restart taiga-back
```

### 4.2 Webhook de Taiga falla al serializar objetos

**Síntoma:** Al crear una tarea, el servidor devuelve `Server application error` con `AttributeError: 'NoneType' object has no attribute 'pk'`.

**Causa:** El webhook de Taiga (id: 1, "Notificaciones Telegram (n8n)") intenta serializar el objeto recién creado, pero algunos campos son `None` y el serializador falla.

**Solución aplicada:** Eliminar el webhook problemático de la base de datos de Taiga:

```bash
docker exec taiga-postgres psql -U taiga -d taiga -c "DELETE FROM webhooks_webhook WHERE id = 1;"
```

Si necesitas re-crear el webhook, configura correctamente el campo `key` y permite la URL en la configuración de Taiga.

### 4.3 POST /api/v1/users retorna 405

**Síntoma:** Al intentar crear un usuario vía API REST, devuelve `405 NotSupported`.

**Causa:** Taiga no permite crear usuarios vía API REST.

**Solución:** Crear usuarios vía `manage.py shell` dentro del contenedor `taiga-back`:

```bash
./taiga-users.sh create-shell <username> <email> <password> [first_name] [last_name]
```

O directamente:

```bash
docker exec -it taiga-back python manage.py shell
```

---

## 4.4 Comandos de verificación

```bash
# Verificar que Taiga responde
curl -s http://127.0.0.1:4021/api/v1/ | head -5

# Verificar que Taiga Front responde
curl -s http://127.0.0.1:4022/ | head -5

# Verificar contenedores
sudo docker ps --filter name=taiga --format "table {{.Names}}\t{{.Status}}"

# Autenticarse y obtener token
source scripts/taiga-config.env
./taiga-auth.sh

# Ejecutar suite de tests
./test-taiga-suite.sh

# Listar tareas del proyecto "Prueba"
./taiga-tasks.sh list 1

# Listar webhooks del proyecto
./taiga-webhooks.sh list 1

# Verificar logs de Taiga
docker logs taiga-back --tail 20
```

---

## 5. Seguridad

- **Nunca commitear** `taiga-config.env` con credenciales reales
- Usar `taiga-config.env.example` como plantilla
- El token de autenticación se guarda en `/tmp/taiga-token.txt` (permisos 600)
- Todos los servicios están en `127.0.0.1` — usar túnel SSH para acceso externo
- No commitear credenciales ni tokens en repositorios de Git

---

## 6. Archivos del proyecto

| Archivo | Propósito |
|---------|-----------|
| `README.md` | Propósito y guía de uso |
| `CONSUMO-VPS.md` | Consumo de recursos del VPS |
| `TODO.md` | Lista de tareas con estados |
| `HOWTO-TAIGA.md` | Este documento |
| `scripts/taiga-config.env.example` | Plantilla de configuración |
| `scripts/taiga-lib.sh` | Librería compartida (auth, API, helpers JSON) |
| `scripts/taiga-auth.sh` | Autenticación |
| `scripts/taiga-tasks.sh` | Gestión de tareas |
| `scripts/taiga-user-stories.sh` | Gestión de user stories |
| `scripts/taiga-epics.sh` | Gestión de epics |
| `scripts/taiga-issues.sh` | Gestión de issues |
| `scripts/taiga-users.sh` | Gestión de usuarios/membresías |
| `scripts/taiga-webhooks.sh` | Gestión de webhooks |
| `scripts/taiga-projects.sh` | Gestión de proyectos, milestones y versiones |
| `scripts/taiga-tags.sh` | Gestión de etiquetas/tags |
| `scripts/taiga-priorities.sh` | Gestión de prioridades |
| `scripts/taiga-severities.sh` | Gestión de severidades |
| `scripts/test-taiga-suite.sh` | Suite de tests de validación |

---

## 7. Pendientes

| Tarea | Estado |
|-------|--------|
| Resolver problema DNS en contenedor taiga-back (para validar scripts de escritura) | ✅ Resuelto (DNS configurado en /etc/docker/daemon.json) |
| Eliminar webhook problemático de Taiga | ✅ Resuelto (eliminado de la base de datos) |
| Crear milestones en proyecto "Prueba" | ✅ Probado y funcionando |
| Crear página wiki `06-ui-ux` | ❌ Pendiente |
| Actualizar `00-plan-y-estrategia` con constancia | 🔄 En curso |

---

## 8. Caso práctico: crear y gestionar una tarea completa

Ejemplo completo de uso de los scripts:

```bash
# 1. Autenticar
./taiga-auth.sh

# 2. Crear una tarea
./taiga-tasks.sh create "Implementar login con OAuth2" "Implementar login con Google y GitHub" "" 1
# Resultado: tarea creada con ID 76

# 3. Asignar a un usuario
./taiga-tasks.sh assign 76 7

# 4. Cambiar estado a "En progreso" (id: 3)
./taiga-tasks.sh status 76 3

# 5. Añadir prioridad alta
./taiga-tasks.sh priority 76 2

# 6. Añadir severidad alta
./taiga-tasks.sh severity 76 2

# 7. Añadir comentario
./taiga-tasks.sh comment 76 "Hecha investigación inicial sobre OAuth2"

# 8. Añadir tag
./taiga-tasks.sh tag-add 76 "urgente"

# 9. Verificar estado final
./taiga-tasks.sh get 76
```

---

## 9. Referencias cruzadas

- `README.md` — propósito y guía de uso del proyecto tunear-taiga
- `CONSUMO-VPS.md` — consumo de recursos del VPS
- `TODO.md` — lista de tareas con estados
- `HOWTO-VPS-CONFIG.md` — guía completa de servicios, puertos y acceso al VPS
- `scrum-master.config.json` — configuración del proyecto Scrum Master (n8n, Taiga, Wiki.js)

---

## 10. Notas importantes

- **Puerto Taiga API:** `http://127.0.0.1:4021/api/v1` (cambiado de 8000 a 4021)
- **Taiga Front:** `http://127.0.0.1:4022` (cambiado de 8100 a 4022)
- **PostgreSQL Taiga:** `127.0.0.1:4020` (cambiado de 5433 a 4020)
- **Auth:** Usar `username` (email), no `email`, en el endpoint `/auth`
- **POST /api/v1/users:** Retorna 405 NotSupported. Usar `manage.py shell` para crear usuarios.
- **Webhooks:** El webhook original (id: 1) fue eliminado de la base de datos porque fallaba al serializar objetos. Re-crear con cuidado.
- **Credenciales:** `admin@admin.com` / `Admin123456!`

---

## 11. Reglas de obligado cumplimiento — Uso de scripts de gestión

**Es obligatorio usar los scripts de esta carpeta (`scripts/`) para cualquier operación en Taiga.** No se permite realizar cambios directamente en la base de datos ni ejecutar comandos `curl` sueltos contra la API sin pasar por los scripts proporcionados.

**Razón:** Los scripts contienen las validaciones, formateo de payloads y manejo de errores necesarios para mantener la integridad de los datos en Taiga. Ejecutar llamadas directamente a la API puede dejar datos inconsistentes o romper las relaciones entre entidades (epics, user stories, tareas, issues, milestones, etc.).

**Operaciones que SIEMPRE deben hacerse mediante los scripts:**
- Crear, actualizar o eliminar tareas, user stories, epics e issues
- Asignar usuarios a tareas o proyectos
- Cambiar estado, prioridad o severidad de cualquier entidad
- Añadir comentarios o etiquetas
- Crear o modificar proyectos, milestones y versiones
- Crear o eliminar webhooks
- Crear o modificar roles, credenciales o usuarios

---

## 12. Reportar errores en el uso de scripts

Si encuentras cualquier error al ejecutar cualquiera de los scripts de gestión de Taiga, **debes documentarlo obligatoriamente en los ficheros de mejora continua**:

### Dónde documentar
Edita los archivos correspondientes en `/home/ubuntu/proyectos/tunear-taiga/mejora-continua-*.md`:

| Archivo | Cuándo usarlo |
|---------|---------------|
| `mejora-continua-n8n.md` | Problemas relacionados con n8n, webhooks o integraciones |
| `mejora-continua-jefe-de-proyecto.md` | Problemas de planificación, roles o permisos |
| `mejora-continua-config-vps.md` | Problemas de configuración del VPS, Docker, puertos o red |
| `mejora-continua-otros.md` | Cualquier otro problema no cubierto arriba |

### Qué documentar
Cada entrada de error debe incluir:
1. **Fecha y hora** del error
2. **Script ejecutado** y comando completo
3. **Mensaje de error completo** (incluyendo traceback si lo hay)
4. **Contexto** (qué estabas intentando hacer, en qué proyecto)
5. **Solución aplicada** (si la hay) o "pendiente de resolver"
6. **Versión del script** (revisar el historial de commits del repositorio)

---

## 13. Necesidades no implementadas — Proponer mejoras

Si necesitas una funcionalidad que **no está implementada** en los scripts actuales:

### 1. Documentar la necesidad
Edita el archivo `mejora-continua-otros.md` con:
- **Nombre de la funcionalidad** que necesitas
- **Por qué la necesitas** (contexto y caso de uso)
- **Prioridad** (alta, media, baja)

### 2. Proponer la solución
Incluye en el mismo documento:
- **Cómo crees que debería implementarse** (qué parámetros, qué campos, qué flujo)
- **Ejemplo de uso** del comando que te gustaría tener
- **Si tienes una solución propuesta**, incluye el código o pseudocódigo

### 3. Ejemplo de entrada en `mejora-continua-otros.md`:

```markdown
## Necesidad: Crear user story vinculada a epic existente

**Descripción:** Necesito crear una user story y asociarla automáticamente a un epic existente al momento de crearla.

**Por qué:** Actualmente se crea la user story y luego hay que editarla para asignarle el epic. Esto es propenso a errores si se olvida.

**Solución propuesta:** Añadir parámetro opcional `--epic-id` al comando `taiga-user-stories.sh create` que automáticamente vincule la US al epic especificado.

**Estado:** Pendiente de implementar
```

---

## 11. Referencias cruzadas

- `README.md` — propósito y guía de uso del proyecto tunear-taiga
- `CONSUMO-VPS.md` — consumo de recursos del VPS
- `TODO.md` — lista de tareas con estados
- `HOWTO-VPS-CONFIG.md` — guía completa de servicios, puertos y acceso al VPS
- `scrum-master.config.json` — configuración del proyecto Scrum Master (n8n, Taiga, Wiki.js)

---

## 12. Notas importantes

- **Puerto Taiga API:** `http://127.0.0.1:4021/api/v1` (cambiado de 8000 a 4021)
- **Taiga Front:** `http://127.0.0.1:4022` (cambiado de 8100 a 4022)
- **PostgreSQL Taiga:** `127.0.0.1:4020` (cambiado de 5433 a 4020)
- **Auth:** Usar `username` (email), no `email`, en el endpoint `/auth`
- **POST /api/v1/users:** Retorna 405 NotSupported. Usar `manage.py shell` para crear usuarios.
- **Webhooks:** El webhook original (id: 1) fue eliminado de la base de datos porque fallaba al serializar objetos. Re-crear con cuidado.
- **Credenciales:** `admin@admin.com` / `Admin123456!`

---

**Fin del documento.** Mantener actualizado tras cada cambio en la instancia Taiga.
