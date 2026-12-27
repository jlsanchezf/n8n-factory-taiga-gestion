# Mejora continua — Otros

[EN GENERACIÓN]

## Flujo autónomo — Interacción cliente mínima

Este fichero documenta el flujo de trabajo autónomo para el tuning de Taiga, minimizando la interacción con el cliente.

## Pasos del flujo

1. Auditar instancia Taiga actual (proyectos, roles, flujos)
2. Crear plantilla "Scrum Genérico" como `DEFAULT_PROJECT_TEMPLATE`
3. Crear agent users y añadirlos al proyecto piloto
4. Configurar webhooks y automatizaciones (n8n → Telegram)
5. Crear milestones y flujos de trabajo
6. Documentar en Wiki.js
7. Test final con cambio real en Taiga

## Herramientas utilizadas

- MCP de Wiki.js: `http://127.0.0.1:3000/_mcp`
- MCP de Taiga: `http://127.0.0.1:8000/api/v1`
- MCP de n8n: `http://localhost:5678/mcp-server/http`
- Taiga `manage.py shell` para creación de usuarios (POST /users retorna 405)

## Archivos generados

| Archivo | Propósito |
|---------|-----------|
| `README.md` | Guía del proyecto |
| `CONSUMO-VPS.md` | Consumo de recursos del VPS |
| `TODO.md` | Lista de tareas con estados |
| `n8n-workflow-taiga-telegram.json` | Definición del workflow n8n |
