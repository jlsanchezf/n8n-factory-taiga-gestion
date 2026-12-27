# 06 - Automatizaciones

Las automatizaciones reducen tareas repetitivas, evitan olvidos y hacen que Taiga funcione con menos intervención manual. En Taiga muchas de estas reglas se logran con webhooks, integraciones o flujos de trabajo; otras son acuerdos de equipo.

---

## 1. Reglas de automatización sugeridas

| # | Regla | Disparador | Acción | Herramienta en Taiga |
|---|-------|-----------|--------|----------------------|
| 1 | Notificar al PO cuando una historia pasa a `Done` | Cambio de estado de User Story | Mensaje a Slack / correo | Webhook |
| 2 | Asignar a QA cuando se crea un Issue tipo bug | Creación de Issue | Asignar responsable QA | Flujo / acuerdo de equipo |
| 3 | Recordatorio de tarea sin actividad en 3 días | Tarea sin actualizar | Notificación al asignado | Webhook + script externo |
| 4 | Mover historia a `Blocked` si tiene un PR abierto sin revisar | PR sin revisión > 2 días | Cambiar estado / comentario | Webhook + GitHub |
| 5 | Cerrar automáticamente tareas hijas cuando la historia se cierra | Historia → `Done` | Marcar tareas como `Done` | Webhook / acuerdo |
| 6 | Notificar al asignado cuando se le asigna una tarea | Asignación de tarea | Mensaje directo / correo | Notificación nativa de Taiga |
| 7 | Archivo automático de épicos completados | Épico → `Done` | Mover a `Archived` | Acuerdo de equipo / webhook |

---

## 2. Automatizaciones "de bajo código" (acuerdos de equipo)

No todo necesita un script. Algunas automatizaciones son simplemente reglas que el equipo acuerda seguir:

- **Daily:** Revisar tarjetas en `Blocked` y desbloquearlas o escalar.
- **Fin de sprint:** Mover todo lo que no se terminó de vuelta a `Backlog` o `Ready`.
- **Cada lunes:** Revisar historias sin actualizar en 7 días y decidir si se cierran o se reasignan.
- **Cuando se crea un Issue:** Siempre poner severidad y asignar un área.

---

## 3. Automatizaciones con webhook + script externo (ejemplo)

Si necesitas lógica más avanzada (recordatorios, sincronización con otros sistemas), puedes crear un pequeño servidor que reciba webhooks de Taiga.

### Ejemplo de flujo (recordatorio de tareas paradas)

```
Taiga (task.update, sin cambios en 3 días)
       ↓ webhook
Servidor externo (Node / Python / n8n)
       ↓
Envía mensaje de Slack al asignado: "Tu tarea #XX no se actualizó en 3 días"
```

Puedes usar herramientas como **n8n**, **Make**, **Zapier** o un script propio para esto sin tocar el core de Taiga.

---

## 4. Reglas de oro de automatización

1. **Empieza poco:** Una o dos reglas al principio. Más reglas = más ruido.
2. **Mide el ruido:** Si el equipo empieza a ignorar las notificaciones, reduce la frecuencia.
3. **Nada crítico sin respaldo humano:** Una automatización puede fallar. Una persona debe revisar lo importante.
4. **Documenta cada regla:** Qué dispara qué, para que el equipo lo sepa.

---

## 5. Checklist de automatizaciones

- [ ] Se definieron 2-3 reglas iniciales (no más al empezar)
- [ ] Cada regla tiene un disparador y una acción claros
- [ ] Las notificaciones automáticas no saturan a nadie
- [ ] Hay una persona responsable de revisar que las automatizaciones funcionen
- [ ] Las reglas están documentadas para el equipo

---

**Siguiente área:** [`06-UI-UX-Y-PERSONALIZACION.md`](./06-UI-UX-Y-PERSONALIZACION.md)