# 05 - Integraciones y webhooks

Conectar Taiga con el resto de tu stack evita doble entrada de datos y mantiene al equipo informado sin salir de sus herramientas habituales.

---

## 1. Integraciones principales sugeridas

| Integración | Para qué | Valor para el equipo |
|-------------|----------|----------------------|
| **GitHub / GitLab / Bitbucket** | Vincular commits, ramas y PRs a Historias e Issues | Traceabilidad: desde el código ves a qué tarea pertenece, y desde Taiga ves el estado del PR |
| **Slack / Microsoft Teams** | Notificaciones de eventos clave | El equipo se entera al instante de cambios sin entrar a Taiga |
| **Correo electrónico** | Notificaciones y respuestas por email | Usuarios que no viven en Taiga pueden participar |
| **Webhooks** | Enviar datos de Taiga a otras herramientas | Automatizaciones personalizadas, dashboards, sincronización |

---

## 2. GitHub / GitLab / Bitbucket (control de versiones)

### Qué conectar
- **Referencias en commits:** Al escribir `refs #123` o `fixes #123` en un commit, Taiga vincula ese commit a la Historia o Issue #123.
- **Pull Requests:** Se muestran vinculados a la historia correspondiente.

### Cómo configurar (en Taiga)
1. Ve a **Proyecto → Configuración → Integraciones**.
2. Elige GitHub / GitLab / Bitbucket y autoriza la conexión.
3. Selecciona el repositorio a vincular.
4. En el repositorio, configura el webhook apuntando a la URL que te da Taiga (se muestra en la misma pantalla de integraciones).

### Buenas prácticas de commits
```
git commit -m "Implementa login de usuario refs #45"
git commit -m "Corrige error de validación fixes #78"
```
- `refs #N` = vincula el commit a la historia/issue N sin cerrarla.
- `fixes #N` = vincula y puede cambiar el estado (depende del flujo configurado).

---

## 3. Slack / Microsoft Teams

### Notificaciones sugeridas

| Evento | Canal de Slack | Por qué |
|--------|--------------|---------|
| Historia cambiada a `Done` | `#equipo-dev` | Celebra avances y avisa al PO |
| Issue de tipo `Bug` creado | `#soporte` o `#qa` | Respuesta rápida a incidentes |
| Tarea asignada a alguien | Canal del usuario o privado | Avisa directo al responsable |
| Épico completado | `#equipo-dev` + `#direccion` | Hito importante del producto |

### Cómo configurar
1. En Taiga: **Proyecto → Configuración → Integraciones → Slack** (o webhook genérico).
2. Copia el URL del webhook de Slack desde tu canal de Slack.
3. Pégalo en Taiga y selecciona los eventos que quieres notificar.

> ⚠️ **No notifiques todo.** Solo los eventos importantes, o el equipo silenciará el canal y las notificaciones dejarán de servir.

---

## 4. Webhooks personalizados

Los webhooks permiten que Taiga avise a un servidor externo cuando ocurre algo.

### Eventos útiles para webhook

| Evento | Payload incluye | Caso de uso |
|--------|-----------------|-------------|
| `userstory.create` / `userstory.update` | Datos de la historia | Sincronizar con otra herramienta de gestión |
| `task.assign` | Quién se asignó la tarea | Asignar en otro sistema |
| `issue.create` | Datos del incidente | Abrir ticket en servicio de soporte externo |
| `milestone.update` | Cambio de hito | Actualizar roadmap compartido |

### Ejemplo de URL de webhook
```
https://tu-servidor.com/webhooks/taiga
```

### Seguridad
- Valida la firma del webhook si Taiga la soporta.
- Usa HTTPS siempre.
- No expongas endpoints sensibles sin autenticación.

---

## 5. Correo electrónico

- Configura el servidor SMTP de Taiga para que envíe notificaciones por email.
- Activa notificaciones por correo para usuarios que no entran a Taiga a diario.
- Permite responder por correo para comentar en Historias o Issues (si tu versión lo soporta).

---

## 6. Checklist de integraciones

- [ ] Repositorio de código vinculado al proyecto en Taiga
- [ ] Commits usan `refs #N` o `fixes #N` para vincularse
- [ ] Webhook del repositorio configurado y probado
- [ ] Canal de Slack/Teams para notificaciones de Taiga
- [ ] Solo eventos importantes notifican (no hay ruido excesivo)
- [ ] SMTP configurado para notificaciones por correo
- [ ] Al menos un webhook personalizado probado (si lo necesitan)
- [ ] Documentado cómo se vinculan commits a tareas

---

## 7. Ejemplo rápido: notificar a Slack cuando una historia pasa a Done

1. Crea un webhook en Slack para tu canal (Slack → Configuración del canal → Incoming Webhooks).
2. Copia la URL del webhook.
3. En Taiga: **Proyecto → Configuración → Integraciones → Webhooks**.
4. Añade webhook: evento `userstory.update`, URL del Slack, y filtra cuando `new_status == Done`.
5. Prueba moviendo una historia a `Done`.

---

**Siguiente área:** [`05-AUTOMATIZACIONES.md`](./05-AUTOMATIZACIONES.md) y [`06-UI-UX-Y-PERSONALIZACION.md`](./06-UI-UX-Y-PERSONALIZACION.md)