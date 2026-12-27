# 04 - Plantillas de proyecto

Las plantillas te permiten crear proyectos nuevos en minutos, con la estructura, flujos, hitos y elementos iniciales ya definidos. Ideal para un equipo que lanza proyectos con frecuencia.

---

## 1. Plantillas sugeridas

| Plantilla | Metodología | Cuándo usarla |
|-----------|-------------|---------------|
| `Proyecto Scrum Estándar` | Scrum | Desarrollo de producto con sprints, PO y equipo de dev |
| `Proyecto Kanban Operativo` | Kanban | Operaciones, soporte, mantenimiento, flujo continuo |
| `Proyecto de Soporte / Bugs` | Kanban + Issues | Gestión de incidencias y errores de producción |
| `Proyecto de Onboarding` | Scrum simple | Procesos internos de integración de nuevos empleados |

---

## 2. Contenido recomendado por plantilla

### A) Proyecto Scrum Estándar

**Historias de usuario de ejemplo (estructura, no contenido real):**
- `US-001`: Como usuario, quiero iniciar sesión para acceder al sistema.
- `US-002`: Como usuario, quiero recuperar mi contraseña si la olvido.
- `US-003`: Como administrador, quiero gestionar usuarios y roles.

**Hitos (milestones) sugeridos:**
- `Sprint 1` — Fundaciones y autenticación
- `Sprint 2` — Módulo principal
- `Sprint 3` — Mejoras y correcciones
- `Lanzamiento MVP` — Versión mínima viable

**Flujo asignado:** Historia de usuario — Scrum (ver `01-FLUJOS-DE-TRABAJO.md`)

**Columnas Kanban del tablero:**
`Backlog` → `Ready` → `In Progress` → `In Review` → `QA` → `Done`

---

### B) Proyecto Kanban Operativo

**Tipos de elemento principales:** Tareas e Issues.

**Columnas Kanban del tablero:**
`To Do` → `Doing` → `Review` → `Done`

**Hitos sugeridos:**
- `Semana 1`, `Semana 2`, ..., o bien `Esta semana`, `Próxima semana`, `Backlog`

---

### C) Proyecto de Soporte / Bugs

**Enfoque:** Issues como elemento principal.

**Estados de Issue sugeridos:**
`New` → `Confirmed` → `In Progress` → `In Review` → `Resolved` → `Closed`

**Campos personalizados sugeridos:**
- `Severidad` (Baja, Media, Alta, Crítica)
- `Origen` (Cliente, QA interno, Monitoreo)
- `SLA` (tiempo máximo de resolución)

---

## 3. Cómo crear una plantilla en Taiga

Taiga no tiene un botón "Exportar como plantilla" nativo en todas las versiones, pero puedes lograrlo así:

1. Crea un proyecto "modelo" con todo lo que quieras reutilizar (flujos, hitos, historias de ejemplo, roles, columnas).
2. Documenta su estructura en un archivo Markdown (como este) para referencia.
3. Para crear un proyecto nuevo basado en el modelo:
   - Crea el proyecto nuevo.
   - Importa/reescribe los hitos y usuarios.
   - Configura el mismo flujo de trabajo.
   - Opcional: usa la API de Taiga para clonar estructura si tienes acceso técnico.

> 💡 Si tu instancia de Taiga soporta **project templates** (versiones recientes), usa **Proyecto → Configuración → Plantillas** para guardar y reutilizar directamente.

---

## 4. Campos personalizados sugeridos (para reutilizar en plantillas)

| Campo | Tipo | Valores sugeridos | Para qué |
|-------|------|-------------------|----------|
| `Prioridad de negocio` | Selección | Alta, Media, Baja | Ordenar qué hacer primero |
| `Solicitante` | Texto | — | Quién pidió la funcionalidad |
| `Área` | Selección | Frontend, Backend, DevOps, UX | Qué equipo lo atiende |
| `Sprint` | Número | 1, 2, 3... | A qué sprint pertenece |
| `Complejidad` | Selección | S, M, L, XL | Esfuerzo estimado (story points simplificado) |

---

## 5. Checklist de plantillas

- [ ] Existe al menos una plantilla Scrum y una Kanban
- [ ] Cada plantilla tiene hitos (milestones) por defecto
- [ ] Cada plantilla incluye el flujo de trabajo asignado
- [ ] Hay columnas de Kanban coherentes con la metodología
- [ ] Los campos personalizados capturan lo importante del negocio
- [ ] El equipo sabe cuál plantilla usar según el tipo de proyecto
- [ ] Se documentó cómo crear un proyecto a partir de una plantilla

---

**Siguiente área:** [`06-UI-UX-Y-PERSONALIZACION.md`](./06-UI-UX-Y-PERSONALIZACION.md) (UI/UX) y [`04-INTEGRACIONES-Y-WEBHOOKS.md`](./04-INTEGRACIONES-Y-WEBHOOKS.md)