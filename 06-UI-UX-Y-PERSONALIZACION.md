# 07 - UI/UX y personalización

Una interfaz adaptada al equipo mejora la adopcción y reduce la fricción diaria. Esta guía cubre tema visual, marca, columnas, campos personalizados y vistas.

---

## 1. Tema visual

Taiga ofrece temas como **Taiga** (clásico) y **Taiga Event** (más moderno/oscuro), además de opciones claro/oscuro.

| Recomendación | Por qué |
|---------------|---------|
| Deja que cada usuario elija su tema (claro / oscuro) | Comodidad personal, menos fatiga visual |
| Usa el mismo tema por defecto en toda la instancia | Consistencia visual para el equipo |
| Activa el modo oscuro si el equipo trabaja muchas horas frente a pantalla | Reduce cansancio visual |

**Dónde:** Configuración del usuario / Configuración de la instancia (según versión).

---

## 2. Marca y colores

| Elemento | Qué personalizar | Sugerencia |
|----------|------------------|------------|
| Logo | Encabezado de Taiga | Logo de tu empresa o producto |
| Colores principales | Encabezado y elementos activos | Colores de tu marca (mantén contraste suficiente) |
| Nombre de la instancia | Título que ven los usuarios | Nombre claro del equipo/proyecto |

> ⚠️ Evita colores muy similares para estados diferentes en el tablero Kanban; deben distinguirse a simple vista.

---

## 3. Columnas del tablero Kanban

Adapta las columnas a cómo trabaja realmente el equipo, no a lo que dice un libro.

### Ejemplo Scrum
```
Backlog → Ready → In Progress → In Review → QA → Done
```

### Ejemplo Soporte / Operaciones
```
To Do → Doing → Waiting for client → Review → Done
```

### Consejos
- No más de 7-8 columnas; el tablero se vuelve ilegible.
- Añade una columna `Blocked` o `Waiting` si el equipo tiene dependencias externas.
- Usa colores de columna para distinguir tipos de trabajo (ej. tareas vs bugs).

**Dónde:** Tablero → Configurar columnas.

---

## 4. Campos personalizados

Añade campos que capturen lo importante para tu negocio y que Taiga no trae por defecto.

| Campo | Tipo | Valores sugeridos | Útil para |
|-------|------|-------------------|-----------|
| `Prioridad de negocio` | Selección | Alta, Media, Baja | Decidir qué hacer primero |
| `Solicitante` | Texto corto | — | Quién pidió la funcionalidad |
| `Área / Equipo` | Selección | Frontend, Backend, DevOps, UX, QA | Quién lo atiende |
| `Complejidad` | Selección | S, M, L, XL | Esfuerzo estimado (story points simple) |
| `Sprint` | Número o selección | 1, 2, 3… | A qué sprint pertenece |
| `Origen` | Selección | Cliente, QA interno, Monitoreo | De dónde vino el issue |

**Dónde:** Proyecto → Configuración → Campos personalizados (según versión de Taiga).

---

## 5. Vistas guardadas

Crea vistas filtradas que el equipo use a diario y guárdalas para no tener que reconstruirlas.

| Vista | Filtro | Para quién |
|-------|--------|------------|
| `Mis tareas` | Asignado a mí + estado != Done | Cada miembro |
| `Por revisar` | Estado = In Review + asignado a QA | QA |
| `Bloqueadas` | Estado = Blocked | Todo el equipo (daily) |
| `Sprint actual` | Hito = Sprint X | Equipo de desarrollo |
| `Bugs críticos` | Tipo = Issue + severidad = Crítica | QA y liderazgo |

**Dónde:** En el listado, aplica filtros y guarda la vista con un nombre.

---

## 6. Checklist de UI/UX

- [ ] Cada usuario puede elegir tema claro/oscuro
- [ ] El logo y colores de la marca están configurados
- [ ] Las columnas del tablero reflejan el flujo real del equipo
- [ ] Hay una columna para bloqueados/en espera
- [ ] Existen campos personalizados útiles para el negocio
- [ ] Hay al menos 3 vistas guardadas útiles para el equipo
- [ ] Los colores de los estados se distinguen bien entre sí

---

**Fin de las áreas de tuning.** Todas las guías están en este repositorio. Recuerda aplicar cambios por fases, probar en un piloto y documentar todo (ver `00-PLAN-Y-ESTRATEGIA.md`).