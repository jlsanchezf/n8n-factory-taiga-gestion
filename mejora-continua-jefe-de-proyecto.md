# Mejora continua — Jefe de proyecto

[EN GENERACIÓN]

## Resumen

Este fichero recopila información pendiente como jefe de proyecto para el tuning de Taiga.

## Tareas pendientes como jefe de proyecto

| Tarea | Estado | Prioridad |
|-------|--------|-----------|
| Crear milestones en proyecto "Prueba" (Sprint 1, 2, 3, Lanzamiento MVP) | Pendiente | Alta |
| Test final end-to-end: cambio real en Taiga → Telegram | Pendiente | Alta |
| Actualizar wiki `00-plan-y-estrategia` con constancia de cambios | En curso | Media |
| Crear página wiki `06-ui-ux` para customización de UI/UX | Pendiente | Baja |
| Documentar constancia de todos los cambios en wiki | En curso | Media |

## Decisiones tomadas

| Decisión | Justificación |
|----------|---------------|
| Plantilla "Scrum Genérico" como `DEFAULT_PROJECT_TEMPLATE` | Todos los proyectos heredan estados estándar de Scrum |
| 5 agent users con rol "Scrum Master" en proyecto "Prueba" | Equipo base para operaciones |
| n8n como intermediario para notificaciones Telegram | Separación de core de Taiga, no tocar el core |

## Pendientes de comunicación

- Solicitar al usuario: confirmación de milestones (fechas de inicio/fin)
- Solicitar al usuario: confirmación de test final en Taiga real
