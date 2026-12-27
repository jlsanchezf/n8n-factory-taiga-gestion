# 02 - Flujos de trabajo y estados

En Taiga, los flujos de trabajo definen los estados por los que pasa cada tipo de elemento (Historia de usuario, Tarea, Issue, Épico) y las transiciones permitidas entre ellos.

Esta guía propone flujos para **Scrum** y **Kanban**. Adáptalos a la realidad de tu equipo.

---

## 1. Flujo de Historias de usuario (User Stories)

### Opción A — Scrum (recomendado para desarrollo de producto)

| Estado | Significado | Quién lo mueve | Siguiente estado típico |
|--------|-------------|----------------|-------------------------|
| `Backlog` | Idea capturada, no priorizada aún | PO / Product Owner | `Ready` |
| `Ready` | Listo para sprint, bien definida y estimada | PO | `In Progress` |
| `In Progress` | En desarrollo activo | Equipo de desarrollo | `In Review` o `Blocked` |
| `In Review` | En revisión de código / QA | Dev / QA | `QA` o `Done` |
| `QA` | Probando / validación funcional | QA | `Done` o `In Progress` (si hay fallos) |
| `Done` | Hecho y aceptado | PO / Stakeholder | — (final) |
| `Blocked` | Bloqueada por dependencia externa | Cualquier miembro | `In Progress` (cuando se desbloquee) |
| `Discarded` | Cancelada / no se hará | PO | — (final) |

### Opción B — Kanban (recomendado para operaciones/soporte)

| Estado | Significado |
|--------|-------------|
| `To Do` | Pendiente de iniciar |
| `Doing` | En curso |
| `Review` | En revisión / validación |
| `Done` | Completado |

---

## 2. Flujo de Tareas

Las tareas desglosan una historia de usuario.

| Estado | Significado | Transición típica |
|--------|-------------|-------------------|
| `To Do` | Pendiente | `In Progress` |
| `In Progress` | En desarrollo | `Review` / `Blocked` |
| `Review` | En revisión | `Done` / `In Progress` |
| `Blocked` | Bloqueada | `In Progress` |
| `Done` | Completada | — (final) |

> Consejo: no sobrecargues las tareas con demasiados estados. Cuanto más simple, más se usa.

---

## 3. Flujo de Issues (bugs / incidencias)

| Estado | Significado | Quién lo mueve |
|--------|-------------|----------------|
| `New` | Nuevo issue reportado | Reportero |
| `Confirmed` | Confirmado y válido | QA / Líder técnico |
| `In Progress` | Se está corrigiendo | Desarrollo |
| `In Review` | Corrección en revisión | QA |
| `Resolved` | Resuelto, pendiente de cierre | QA |
| `Closed` | Cerrado definitivamente | QA / PO |
| `Reopened` | Reabierto (el fallo persistió) | Cualquier miembro |
| `Won't Fix` | No se corregirá | PO / Admin |

---

## 4. Flujo de Épicos (opcional pero recomendado)

| Estado | Significado |
|--------|-------------|
| `Open` | Épico activo |
| `In Progress` | Al menos una historia en curso |
| `Review` | Todas las historias hechas, validando el épico |
| `Done` | Épico completado |
| `Archived` | Archivado (no se usa más) |

---

## 5. Cómo configurarlo en Taiga

1. Ve a **Proyecto → Configuración → Workflows**.
2. Selecciona el tipo de elemento (User Story, Task, Issue, Epic).
3. Crea los estados que necesites y define las transiciones permitidas entre ellos.
4. Asigna colores a cada estado para que se distingan rápido en el tablero Kanban.
5. Guarda y aplica el flujo al proyecto.

> ⚠️ Si cambias estados de un proyecto que ya tiene elementos, Taiga te pedirá asignar un estado nuevo a los elementos que estaban en estados que eliminaste. Planifica esa migración.

---

## 6. Ejemplo de configuración rápida (copiar y adaptar)

### Historia de usuario — Scrum

```
Backlog → Ready → In Progress → In Review → QA → Done
                         ↓              ↓
                    Blocked       (vuelta a In Progress si falla QA)
```

### Issue — Soporte

```
New → Confirmed → In Progress → In Review → Resolved → Closed
                                    ↓
                              Reopened (si el fallo vuelve)
```

---

## 7. Checklist de flujo

- [ ] Cada tipo de elemento tiene al menos 3 estados claros (pendiente, en curso, hecho)
- [ ] Los estados tienen nombres que el equipo entiende sin explicación
- [ ] Hay un estado para bloqueados (`Blocked`) y se revisa en las daily
- [ ] Los colores de los estados se distinguen bien en el tablero
- [ ] El equipo sabe quién es responsable de mover cada estado

---

**Siguiente área:** [`02-ROLES-Y-PERMISOS.md`](./02-ROLES-Y-PERMISOS.md)