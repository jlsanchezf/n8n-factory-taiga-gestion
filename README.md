# 00 - Tuneando Taiga para producción

Este repositorio contiene una guía práctica y listas de recursos para dejar una instancia de **Taiga.io** lo mejor posible, lista para un equipo real en producción.

No es un producto de software: es una **tarea interactiva de configuración y mejora continua** de Taiga.

## ¿Qué cubre esta guía?

| Archivo | Área | Qué encontrarás |
|---------|------|-----------------|
| `00-PLAN-Y-ESTRATEGIA.md` | Plan maestro | Fases, orden recomendado, checklist de éxito |
| `01-FLUJOS-DE-TRABAJO.md` | Workflows / estados | Estados y transiciones para Historias, Tareas, Issues, Épicos (Scrum y Kanban) |
| `02-ROLES-Y-PERMISOS.md` | Roles y permisos | Matriz de permisos por rol y recomendaciones de asignación |
| `03-PLANTILLAS-DE-PROYECTO.md` | Plantillas | Estructura de plantillas de proyecto reutilizables |
| `04-INTEGRACIONES-Y-WEBHOOKS.md` | Integraciones | Webhooks, GitHub/GitLab, Slack, correo y conectores |
| `05-AUTOMATIZACIONES.md` | Automatizaciones | Reglas de negocio y acciones automáticas sugeridas |
| `06-UI-UX-Y-PERSONALIZACION.md` | UI/UX y marca | Temas, colores, logo, campos personalizados, columnas Kanban |

## Cómo usar esta guía

1. **Lee el plan maestro** (`00-PLAN-Y-ESTRATEGIA.md`) para definir el orden y prioridades.
2. **Audita tu instancia actual** antes de tocar nada: qué proyectos, roles y flujos ya existen.
3. **Aplica cambios por área**, empezando por los flujos de trabajo y los roles (afectan a todo lo demás).
4. **Prueba en un proyecto piloto** antes de extender a toda la instancia.
5. **Documenta y capacita** al equipo una vez configurado.

> ⚠️ Todos los cambios de permisos, flujos y plantillas afectan a proyectos reales. Haz una copia de seguridad de tu instancia de Taiga antes de aplicar cambios masivos.

## Empezar

Ve a [`00-PLAN-Y-ESTRATEGIA.md`](./00-PLAN-Y-ESTRATEGIA.md) para comenzar.

---

## 📝 Nota: cómo se subieron estas páginas a la Wiki.js del VPS

Esta sección documenta el proceso seguido para publicar los ficheros `.md` como páginas en la wiki interna (`http://localhost:3000/vps-config/Taiga/`), para servir de referencia en futuras reinstalaciones o reutilización.

### El problema

Al principio se intentó copiar los ficheros `.md` directamente al directorio de la wiki en el filesystem (`/home/ubuntu/vps-config/Taiga/` y `/opt/apps/repos/vps-config/Taiga/`). **Eso no bastó**: Wiki.js (versión 3.8.0, en Docker) no sirve páginas como archivos estáticos del disco. Almacena el contenido en su base de datos PostgreSQL (`wiki-db`, puerto 5434 solo localhost) y lo renderiza desde allí. Por eso, aunque los ficheros estuvieran en disco, la web devolvía `404` y no aparecían en el audit log de la wiki.

### La solución: usar el MCP de Wiki.js

Wiki.js expone un servidor MCP en `http://127.0.0.1:3000/_mcp` que requiere autenticación Bearer con un token de API. Las credenciales viven en `/home/ubuntu/wiki-mcp.env` (permisos `600`, no subir a git).

El método usado fue `tools/call` → `create_page` con estos parámetros mínimos:

| Campo | Valor usado | Obligatorio |
|-------|-------------|-------------|
| `path` | `vps-config/taiga/readme`, `vps-config/taiga/00-plan-y-estrategia`, etc. | Sí |
| `locale` | `en` (el sitio tiene solo este locale activo) | Sí |
| `title` | Título legible de la página | Sí |
| `content` | Contenido completo en Markdown (leído directamente de cada `.md`) | Sí |
| `reason` | Motivo del cambio (se guarda en el historial) | Sí |

Ejemplo de llamada (resumido):

```bash
source /home/ubuntu/wiki-mcp.env

curl -s -X POST "$WIKI_MCP_URL" \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer $WIKI_API_TOKEN" \
  -d '{
    "jsonrpc":"2.0",
    "id":1,
    "method":"tools/call",
    "params":{
      "name":"create_page",
      "arguments":{
        "path":"vps-config/taiga/00-plan-y-estrategia",
        "locale":"en",
        "title":"Plan maestro y estrategia de tuning",
        "content":"...contenido markdown...",
        "reason":"Crear página de plan maestro de tuning de Taiga"
      }
    }
  }'
```

### Resultado

- Las **8 páginas** se crearon con éxito (HTTP 200 cada una).
- Todas con `publishState: "published"`.
- Cada una tiene su `versionId` y `url` devueltas por el MCP.
- Las páginas son accesibles en `http://localhost:3000/vps-config/taiga/<slug>`.

### Dónde quedaron los ficheros

| Ubicación | Contenido | Estado git |
|-----------|-----------|------------|
| `/home/ubuntu/proyectos/tunear-taiga/*.md` | Ficheros fuente originales | Proyecto local (no git) |
| `/home/ubuntu/vps-config/Taiga/*.md` | Copia local en el VPS | No versionado |
| `/opt/apps/repos/vps-config/Taiga/*.md` | Copia en el repositorio git `vps-config` | `untracked` (pendiente de `git add`/`commit`) |
| Wiki.js (puerto 3000) | Páginas publicadas vía MCP | En base de datos de la wiki |

### ⚠️ Error inicial y cómo se resolvió

En el primer intento se ejecutó un script JavaScript *inline* que usaba *template literales* (comillas invertidas `` ` ``) para empaquetar el contenido Markdown. Como el propio Markdown de las guías contiene bloques de código con backticks, el script rompió la sintaxis y lanzó:

```
SyntaxError: Unexpected identifier 'Backlog'
```

**Ninguna página se subió en ese intento.**

**Resolución:** Se escribió el script a un archivo temporal en disco (`/tmp/opencode/wiki-upload-taiga.js`) que lee los ficheros `.md` directamente con `fs.readFileSync` (sin template literales, sin problemas de escaping), y se ejecutó con `node`. Tras eso, las **8 páginas se subieron con HTTP 200** cada una.

### Para la próxima vez

1. No copies ficheros `.md` al disco esperando que aparezcan en la wiki.
2. Usa el MCP (`create_page` para nuevas, `update_page` para existentes —requiere `baseVersionId` obtenido con `get_page`).
3. **No uses template literales con backticks para empaquetar Markdown** dentro de un script JavaScript; lee el fichero con `fs.readFileSync` y envía su contenido como string plano.
4. Carga siempre el token desde `/home/ubuntu/wiki-mcp.env`.
5. Después de crear/actualizar, Wiki.js renderiza automáticamente (típicamente < 30 s). Si no aparece, revisa `docker logs wiki --tail 20 | grep -i render`.