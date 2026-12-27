# Mejora continua — Configuración del VPS

[EN GENERACIÓN]

## Servicios del VPS utilizados por este proyecto

| Servicio | Puerto | Estado | Observaciones |
|----------|--------|--------|---------------|
| n8n | 127.0.0.1:5678 | Activo | Workflow `bCSAz9aNoyDQhofI` publicado |
| Taiga back | 127.0.0.1:8000 | Activo | Proyecto "Prueba" (id: 1) |
| Taiga front | 127.0.0.1:8100 | Activo | — |
| Wiki.js | 127.0.0.1:3000 | Activo | 8 páginas bajo `vps-config/taiga/*` |
| PostgreSQL Taiga | 127.0.0.1:5433 | Activo | Solo lectura vía MCP |

## Cambios de configuración realizados

| Configuración | Valor anterior | Valor actual | Archivo |
|---------------|---------------|--------------|---------|
| `DEFAULT_PROJECT_TEMPLATE` | `scrum` | `scrum-generico` | `/taiga-back/settings/config.py` |
| `WEBHOOKS_ALLOW_PRIVATE_ADDRESS` | `False` | `True` | `/taiga-back/settings/config.py` |

## Pendientes del VPS (pendientes críticos del HOWTO)

| Pendiente | Descripción |
|-----------|-------------|
| DNS/SPF/DKIM/DMARC | Para `mailsetup.org` — evitar spam |
| rDNS / PTR | Para IP → `mail.mailsetup.org` |
| GitHub | Agregar clave SSH pública |
| Contraseña n8n | Cambiar `ChangeMeImmediately` |
