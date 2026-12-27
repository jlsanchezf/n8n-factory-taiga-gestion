# 01 - Plan maestro y estrategia de tuning

**Objetivo:** Dejar la instancia de Taiga lista para un equipo real en producción, con flujos claros, permisos seguros, plantillas reutilizables, integraciones conectadas, automatizaciones útiles y una interfaz adaptada al equipo.

**Principio rector:** Cambiar poco a poco, probar en un piloto y documentar todo antes de extender a la instancia completa.

---

## Orden recomendado de fases

| Fase | Área | Por qué va en este orden | Entregable clave |
|------|------|--------------------------|------------------|
| 1 | Auditoría y diagnóstico | No puedes mejorar lo que no mides | Inventario actual de proyectos, roles, flujos e integraciones |
| 2 | Flujos de trabajo (workflows) | Define cómo se mueve el trabajo; es la base de todo | Estados y transiciones por tipo de elemento |
| 3 | Roles y permisos | Quién puede hacer qué; depende del flujo definido | Matriz de permisos aplicada |
| 4 | Plantillas de proyecto | Reutiliza lo bueno en cada nuevo proyecto | Plantillas listas para clonar |
| 5 | UI/UX y personalización | Que el equipo se sienta cómodo desde el día 1 | Temas, colores, columnas, campos personalizados |
| 6 | Integraciones y webhooks | Conecta Taiga con el resto del stack | Webhooks y conectores activos |
| 7 | Automatizaciones | Reduce tareas repetitivas y errores humanos | Reglas de negocio activas |
| 8 | Documentación, capacitación y lanzamiento | El equipo debe saber usar lo configurado | Guía de uso interna y sesión de entrenamiento |

---

## Fase 1 — Auditoría y diagnóstico (semana 1)

Antes de tocar nada, registra el estado actual:

- [ ] Lista de proyectos activos y su tipo (Scrum / Kanban / plantilla vacía)
- [ ] Número de usuarios y sus roles actuales
- [ ] Flujos de trabajo usados por defecto en cada proyecto
- [ ] Integraciones ya configuradas (GitHub, GitLab, Slack, correo, webhooks)
- [ ] Campos personalizados existentes
- [ ] Cuellos de botella reportados por el equipo (ej. "no sabemos quién revisa", "las tareas se quedan paradas")

**Pregunta clave al equipo:** ¿Qué te frena o confunde hoy al usar Taiga?

---

## Fase 2 — Flujos de trabajo (semana 2)

Consulta [`01-FLUJOS-DE-TRABAJO.md`](./01-FLUJOS-DE-TRABAJO.md) y aplica:

- [ ] Definir estados para Historias de usuario (Scrum y Kanban)
- [ ] Definir estados para Tareas
- [ ] Definir estados para Issues (bugs / incidencias)
- [ ] Definir estados para Épicos (opcional, recomendado)
- [ ] Configurar transiciones permitidas entre estados
- [ ] Asignar el flujo correcto a cada proyecto según su metodología

---

## Fase 3 — Roles y permisos (semana 3)

Consulta [`02-ROLES-Y-PERMISOS.md`](./02-ROLES-Y-PERMISOS.md) y aplica:

- [ ] Revisar roles existentes en Taiga (Owner, Admin, Member, etc.)
- [ ] Crear/ajustar roles según las necesidades del equipo (ej. "Líder de proyecto", "Solo lectura", "Externo/Cliente")
- [ ] Asignar permisos granulares por rol (ver, crear, editar, eliminar, cambiar estado)
- [ ] Asignar usuarios a los roles correctos en cada proyecto

---

## Fase 4 — Plantillas de proyecto (semana 4)

Consulta [`03-PLANTILLAS-DE-PROYECTO.md`](./03-PLANTILLAS-DE-PROYECTO.md) y aplica:

- [ ] Crear plantilla "Proyecto Scrum estándar"
- [ ] Crear plantilla "Proyecto Kanban operativo"
- [ ] Incluir hitos (milestones) por defecto en cada plantilla
- [ ] Incluir historias de usuario de ejemplo o hitos iniciales
- [ ] Documentar cuándo usar cada plantilla

---

## Fase 5 — UI/UX y personalización (semana 5)

Consulta [`06-UI-UX-Y-PERSONALIZACION.md`](./06-UI-UX-Y-PERSONALIZACION.md) y aplica:

- [ ] Elegir tema visual (claro / oscuro / Taiga / Taiga Event)
- [ ] Configurar colores de la marca (logo, encabezado)
- [ ] Personalizar columnas del tablero Kanban
- [ ] Añadir campos personalizados útiles (prioridad de negocio, solicitante, área, etc.)
- [ ] Configurar vistas guardadas útiles para el equipo

---

## Fase 6 — Integraciones y webhooks (semana 6)

Consulta [`04-INTEGRACIONES-Y-WEBHOOKS.md`](./04-INTEGRACIONES-Y-WEBHOOKS.md) y aplica:

- [ ] Conectar repositorios (GitHub / GitLab / Bitbucket) para referenciar commits y PRs
- [ ] Configurar webhooks para eventos clave (historia cambiada, tarea asignada, issue creado)
- [ ] Enviar notificaciones a Slack / Teams / correo para eventos críticos
- [ ] Probar que las integraciones funcionan en el piloto

---

## Fase 7 — Automatizaciones (semana 7-8)

Consulta [`05-AUTOMATIZACIONES.md`](./05-AUTOMATIZACIONES.md) y aplica:

- [ ] Regla: al mover historia a "Hecho", notificar al dueño del epic
- [ ] Regla: al crear un issue de tipo bug, asignar automáticamente a QA
- [ ] Regla: recordatorio de tareas sin actualizar en X días
- [ ] Revisar que las automatizaciones no generen ruido excesivo

---

## Fase 8 — Documentación, capacitación y lanzamiento (semana 8+)

- [ ] Escribir una guía corta de uso interno ("Cómo trabajamos en Taiga")
- [ ] Registrar los flujos y permisos acordados
- [ ] Hacer una sesión de entrenamiento con el equipo
- [ ] Recopilar feedback tras 2-4 semanas de uso real
- [ ] Ajustar según lo aprendido (mejora continua)

---

## Checklist de éxito (cómo saber que lo dejaste "lo mejor posible")

- [ ] Cada tipo de elemento tiene un flujo claro y el equipo sabe moverlo
- [ ] Nadie tiene permisos de más ni de menos para su rol
- [ ] Un proyecto nuevo se crea en minutos clonando una plantilla
- [ ] Los commits y PRs de GitHub/GitLab se ven vinculados en Taiga
- <|reserved_token_163731|>[ ] El equipo recibe notificaciones solo de lo que le importa
- [ ] Hay campos personalizados que capturan lo importante del negocio
- [ ] Existe una guía escrita y el equipo fue capacitado
- [ ] Se hizo backup antes de cambios masivos

---

## Regla de oro

**Prueba todo en un proyecto piloto primero.** Si algo sale mal, afecta solo al piloto y no a la operación real del equipo.