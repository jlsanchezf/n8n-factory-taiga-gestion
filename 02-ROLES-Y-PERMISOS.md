# 03 - Roles y permisos

En Taiga, los permisos se asignan por **rol dentro de cada proyecto**. Un usuario puede ser `Admin` en un proyecto y `Member` en otro.

Esta guía propone una matriz de roles y permisos pensada para un equipo real en producción.

---

## 1. Roles sugeridos

| Rol | Perfil típico | Para qué sirve |
|-----|---------------|----------------|
| `Owner` | Dueño de la instancia | Control total de la instancia y todos los proyectos |
| `Admin` | Líder de proyecto / PM | Gestiona el proyecto: usuarios, flujos, plantillas, configuración |
| `Member` | Miembro del equipo | Crea y edita historias, tareas, issues; participa en el flujo |
| `Collaborator` | Diseñador, QA externo, stakeholder | Puede ver todo y comentar, editar solo lo que le asignen |
| `Viewer` | Cliente, dirección, auditoría | Solo lectura. No puede crear ni editar nada |
| `External` | Proveedor / cliente externo | Acceso limitado a proyectos específicos, solo lo asignado |

> Taiga trae roles por defecto (`Owner`, `Admin`, `Member`, etc.). Puedes usarlos tal cual o crear roles personalizados desde **Proyecto → Configuración → Roles**.

---

## 2. Matriz de permisos por rol

| Permiso | Owner | Admin | Member | Collaborator | Viewer | External |
|---------|-------|-------|--------|--------------|--------|----------|
| Ver proyecto | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ (solo asignados) |
| Crear proyecto | ✅ | ❌ | ❌ | ❌ | ❌ | ❌ |
| Editar configuración del proyecto | ✅ | ✅ | ❌ | ❌ | ❌ | ❌ |
| Gestionar usuarios del proyecto | ✅ | ✅ | ❌ | ❌ | ❌ | ❌ |
| Crear / editar Historias de usuario | ✅ | ✅ | ✅ | ❌ (solo asignadas) | ❌ | ❌ |
| Cambiar estado de Historias | ✅ | ✅ | ✅ | ❌ | ❌ | ❌ |
| Crear / editar Tareas | ✅ | ✅ | ✅ | ❌ (solo asignadas) | ❌ | ❌ |
| Crear / editar Issues | ✅ | ✅ | ✅ | ⚠️ (reportar solo) | ❌ | ❌ |
| Crear / editar Épicos | ✅ | ✅ | ⚠️ | ❌ | ❌ | ❌ |
| Crear hitos (milestones) | ✅ | ✅ | ⚠️ | ❌ | ❌ | ❌ |
| Comentar en cualquier elemento | ✅ | ✅ | ✅ | ✅ | ❌ | ⚠️ (solo asignados) |
| Adjuntar archivos | ✅ | ✅ | ✅ | ✅ | ❌ | ⚠️ (limitado) |
| Exportar datos | ✅ | ✅ | ❌ | ❌ | ❌ | ❌ |
| Eliminar proyectos / elementos | ✅ | ✅ | ❌ | ❌ | ❌ | ❌ |

**Leyenda:** ✅ = Sí | ❌ = No | ⚠️ = Parcial / con restricciones

---

## 3. Principios de asignación

1. **Mínimo privilegio:** Dale a cada persona solo lo que necesita para trabajar.
2. **Un Owner por instancia:** No multipliques los dueños de instancia.
3. **Uno o dos Admins por proyecto:** Suele ser el Product Owner y/o el Scrum Master / líder técnico.
4. **Member es el rol por defecto** del equipo de desarrollo.
5. **Viewer para dirección y clientes:** pueden seguir el progreso sin romper nada.
6. **External con cuidado:** solo da acceso a proyectos concretos y nunca al panel de administración.

---

## 4. Cómo configurarlo en Taiga

1. Ve a **Proyecto → Configuración → Roles**.
2. Revisa los roles existentes y edita sus permisos según la matriz anterior.
3. Crea roles nuevos si tu equipo necesita perfiles distintos (ej. "Solo QA", "Cliente externo").
4. Ve a **Proyecto → Miembros** y asigna a cada usuario el rol correcto dentro del proyecto.
5. Revisa que los usuarios externos no tengan acceso a proyectos internos sensibles.

---

## 5. Checklist de roles y permisos

- [ ] Cada usuario tiene un rol claro en cada proyecto donde participa
- [ ] Nadie tiene permisos de `Admin` sin justificación
- [ ] Los clientes y dirección tienen rol `Viewer` (solo lectura)
- [ ] Los usuarios externos solo ven los proyectos que les corresponden
- [ ] Se puede crear un nuevo proyecto sin ser Owner de la instancia (si corresponde)
- [ ] Hay al menos dos personas con rol `Admin` en cada proyecto crítico (evita cuellos de botella)

---

**Siguiente área:** [`03-PLANTILLAS-DE-PROYECTO.md`](./03-PLANTILLAS-DE-PROYECTO.md)