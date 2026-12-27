# Mejora continua — n8n

[EN GENERACIÓN]

## Estado actual del flujo n8n → Telegram

| Campo | Valor |
|-------|-------|
| Workflow ID | `bCSAz9aNoyDQhofI` |
| URL | `http://127.0.0.1:5678/workflow/bCSAz9aNoyDQhofI` |
| Estado | Publicado / Activo |
| Credencial | `Telegram n8n-factory API` |
| Chat ID | `6558672114` |
| Webhook Taiga | `http://127.0.0.1:5678/webhook/taiga-telegram` |

## Problema identificado

El nodo "Procesar payload Taiga" (Set) intercepta las variables del webhook y no las pasa correctamente al nodo "Enviar a Telegram", resultando en variables vacías en el mensaje.

## Acción requerida

Desde la UI de n8n (`http://127.0.0.1:5678/workflow/bCSAz9aNoyDQhofI`):

1. Eliminar el nodo "Procesar payload Taiga" (Set)
2. Conectar "Webhook Taiga" directamente a "Enviar a Telegram"
3. Editar nodo "Enviar a Telegram":
   - Text: `=🔔 Notificación Taiga\n\n<b>Evento:</b> {{$json.event_type}}\n<b>Proyecto:</b> {{$json.project}}\n<b>Usuario:</b> {{$json.user}}\n<b>Entidad:</b> {{$json.entity_type}} #{{$json.entity_id}}\n<b>Asunto:</b> {{$json.entity_subject}}`
   - Parse Mode: HTML
4. Publicar el workflow

## Archivo de referencia

- `/home/ubuntu/proyectos/tunear-taiga/n8n-workflow-taiga-telegram.json` — definición corregida (sin nodo Set)

## Próximos pasos

- Test final: disparar cambio real en Taiga "Prueba" y verificar mensaje en Telegram con variables parseadas correctamente