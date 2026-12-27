#!/usr/bin/env bash
# =============================================================================
# taiga-tasks.sh - Gestión completa de tareas en Taiga
# Operaciones: crear, listar, obtener, modificar, asignar, cambiar estado,
#              comentar, adjuntar, asignar tags, prioridad, severidad, eliminar
# =============================================================================

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck disable=SC1090
source "${SCRIPT_DIR}/taiga-lib.sh"

# =============================================================================
# Crear tarea
# Uso: taiga-tasks.sh create <subject> [description] [user_story_id] [project_id]
# =============================================================================
cmd_create() {
  local subject="$1"
  local description="${2:-}"
  local user_story_id="${3:-}"
  local project_id="${4:-${TAIGA_PROJECT_ID}}"

  taiga_check_deps || return 1

  local token
  token="$(get_token)"
  if [[ -z "${token}" ]]; then
    taiga_err "No hay token. Ejecuta: ./taiga-auth.sh"
    return 1
  fi

  local payload
  payload=$(python3 -c "
import json, sys
data = {
    'subject': sys.argv[1],
    'project': int(sys.argv[2]),
    'description': sys.argv[3] if len(sys.argv) > 3 else ''
}
if len(sys.argv) > 4 and sys.argv[4]:
    data['user_story'] = int(sys.argv[4])
print(json.dumps(data))
" "${subject}" "${project_id}" "${description}" "${user_story_id}")

  local response
  response=$(taiga_api "POST" "/tasks" "${payload}")

  local task_id
  task_id=$(taiga_json_id "${response}")

  if [[ -n "${task_id}" ]]; then
    taiga_ok "Tarea creada exitosamente (ID: ${task_id})"
    echo "${response}" | python3 -m json.tool 2>/dev/null || echo "${response}"
  else
    taiga_err "Error al crear tarea"
    echo "${response}"
    return 1
  fi
}

# =============================================================================
# Listar tareas
# Uso: taiga-tasks.sh list [project_id] [status_id] [assigned_to]
# =============================================================================
cmd_list() {
  local project_id="${1:-${TAIGA_PROJECT_ID}}"
  local status_id="${2:-}"
  local assigned_to="${3:-}"

  taiga_check_deps || return 1

  local token
  token="$(get_token)"
  if [[ -z "${token}" ]]; then
    taiga_err "No hay token. Ejecuta: ./taiga-auth.sh"
    return 1
  fi

  local endpoint="/tasks?project=${project_id}"
  if [[ -n "${status_id}" ]]; then
    endpoint="${endpoint}&status=${status_id}"
  fi
  if [[ -n "${assigned_to}" ]]; then
    endpoint="${endpoint}&assigned_to=${assigned_to}"
  fi

  local response
  response=$(taiga_api "GET" "${endpoint}")

  local count
  count=$(taiga_json_count "${response}")
  taiga_ok "Tareas encontradas: ${count}"
  echo "${response}" | python3 -m json.tool 2>/dev/null || echo "${response}"
}

# =============================================================================
# Obtener detalles de una tarea
# Uso: taiga-tasks.sh get <task_id>
# =============================================================================
cmd_get() {
  local task_id="$1"

  taiga_check_deps || return 1

  local token
  token="$(get_token)"
  if [[ -z "${token}" ]]; then
    taiga_err "No hay token. Ejecuta: ./taiga-auth.sh"
    return 1
  fi

  local response
  response=$(taiga_api "GET" "/tasks/${task_id}")

  local error_msg
  error_msg=$(taiga_json_field "${response}" "detail")
  if [[ -n "${error_msg}" ]]; then
    taiga_err "Error al obtener tarea ${task_id}: ${error_msg}"
    return 1
  fi

  echo "${response}" | python3 -m json.tool 2>/dev/null || echo "${response}"
}

# =============================================================================
# Actualizar campo de una tarea
# Uso: taiga-tasks.sh update <task_id> <field> <value>
# =============================================================================
cmd_update() {
  local task_id="$1"
  local field="$2"
  local value="$3"

  taiga_check_deps || return 1

  local token
  token="$(get_token)"
  if [[ -z "${token}" ]]; then
    taiga_err "No hay token. Ejecuta: ./taiga-auth.sh"
    return 1
  fi

  local payload
  payload=$(python3 -c "
import json, sys
print(json.dumps({sys.argv[1]: sys.argv[2]}))
" "${field}" "${value}")

  local response
  response=$(taiga_api "PATCH" "/tasks/${task_id}" "${payload}")

  local error_msg
  error_msg=$(taiga_json_field "${response}" "detail")
  if [[ -n "${error_msg}" ]]; then
    taiga_err "Error al actualizar tarea ${task_id}: ${error_msg}"
    return 1
  fi

  taiga_ok "Tarea ${task_id} actualizada: ${field}=${value}"
}

# =============================================================================
# Asignar usuario a una tarea
# Uso: taiga-tasks.sh assign <task_id> <user_id>
# =============================================================================
cmd_assign() {
  local task_id="$1"
  local user_id="$2"

  taiga_check_deps || return 1

  local token
  token="$(get_token)"
  if [[ -z "${token}" ]]; then
    taiga_err "No hay token. Ejecuta: ./taiga-auth.sh"
    return 1
  fi

  local payload
  payload=$(python3 -c "
import json, sys
print(json.dumps({'assigned_to': int(sys.argv[1])}))
" "${user_id}")

  local response
  response=$(taiga_api "PATCH" "/tasks/${task_id}" "${payload}")

  local error_msg
  error_msg=$(taiga_json_field "${response}" "detail")
  if [[ -n "${error_msg}" ]]; then
    taiga_err "Error al asignar tarea ${task_id}: ${error_msg}"
    return 1
  fi

  taiga_ok "Tarea ${task_id} asignada a usuario ${user_id}"
}

# =============================================================================
# Cambiar estado de una tarea
# Uso: taiga-tasks.sh status <task_id> <status_id>
# =============================================================================
cmd_status() {
  local task_id="$1"
  local status_id="$2"

  taiga_check_deps || return 1

  local token
  token="$(get_token)"
  if [[ -z "${token}" ]]; then
    taiga_err "No hay token. Ejecuta: ./taiga-auth.sh"
    return 1
  fi

  local payload
  payload=$(python3 -c "
import json, sys
print(json.dumps({'status': int(sys.argv[1])}))
" "${status_id}")

  local response
  response=$(taiga_api "PATCH" "/tasks/${task_id}" "${payload}")

  local error_msg
  error_msg=$(taiga_json_field "${response}" "detail")
  if [[ -n "${error_msg}" ]]; then
    taiga_err "Error al cambiar estado de tarea ${task_id}: ${error_msg}"
    return 1
  fi

  taiga_ok "Estado de tarea ${task_id} cambiado a ${status_id}"
}

# =============================================================================
# Añadir comentario a una tarea
# Uso: taiga-tasks.sh comment <task_id> <text>
# =============================================================================
cmd_comment() {
  local task_id="$1"
  local text="$2"

  taiga_check_deps || return 1

  local token
  token="$(get_token)"
  if [[ -z "${token}" ]]; then
    taiga_err "No hay token. Ejecuta: ./taiga-auth.sh"
    return 1
  fi

  local payload
  payload=$(python3 -c "
import json, sys
print(json.dumps({'text': sys.argv[1]}))
" "${text}")

  local response
  response=$(taiga_api "POST" "/tasks/${task_id}/comments" "${payload}")

  local error_msg
  error_msg=$(taiga_json_field "${response}" "detail")
  if [[ -n "${error_msg}" ]]; then
    taiga_err "Error al añadir comentario a tarea ${task_id}: ${error_msg}"
    return 1
  fi

  taiga_ok "Comentario añadido a tarea ${task_id}"
}

# =============================================================================
# Añadir tag a una tarea
# Uso: taiga-tasks.sh tag-add <task_id> <tag_name>
# =============================================================================
cmd_tag_add() {
  local task_id="$1"
  local tag_name="$2"

  taiga_check_deps || return 1

  local token
  token="$(get_token)"
  if [[ -z "${token}" ]]; then
    taiga_err "No hay token. Ejecuta: ./taiga-auth.sh"
    return 1
  fi

  # Primero buscar si el tag existe, si no crearlo
  local tags_response
  tags_response=$(taiga_api "GET" "/tags?project=${TAIGA_PROJECT_ID}")

  local tag_id
  tag_id=$(echo "${tags_response}" | python3 -c "
import sys, json
try:
    data = json.load(sys.stdin)
    for item in data:
        if item.get('name') == sys.argv[1]:
            print(item.get('id', ''))
            break
except Exception:
    print('')
" "${tag_name}" 2>/dev/null)

  if [[ -z "${tag_id}" ]]; then
    # Crear el tag
    local create_payload
    create_payload=$(python3 -c "
import json, sys
print(json.dumps({'name': sys.argv[1], 'project': ${TAIGA_PROJECT_ID}}))
" "${tag_name}")
    local create_response
    create_response=$(taiga_api "POST" "/tags" "${create_payload}")
    tag_id=$(taiga_json_id "${create_response}")
    if [[ -z "${tag_id}" ]]; then
      taiga_err "No se pudo crear el tag '${tag_name}'"
      echo "${create_response}"
      return 1
    fi
  fi

  # Añadir el tag a la tarea
  local payload
  payload=$(python3 -c "
import json
print(json.dumps({'tags': [${tag_id}]}))
")

  local response
  response=$(taiga_api "PATCH" "/tasks/${task_id}" "${payload}")

  local error_msg
  error_msg=$(taiga_json_field "${response}" "detail")
  if [[ -n "${error_msg}" ]]; then
    taiga_err "Error al añadir tag a tarea ${task_id}: ${error_msg}"
    return 1
  fi

  taiga_ok "Tag '${tag_name}' (ID: ${tag_id}) añadido a tarea ${task_id}"
}

# =============================================================================
# Establecer prioridad de una tarea
# Uso: taiga-tasks.sh priority <task_id> <priority_id>
# =============================================================================
cmd_priority() {
  local task_id="$1"
  local priority_id="$2"

  taiga_check_deps || return 1

  local token
  token="$(get_token)"
  if [[ -z "${token}" ]]; then
    taiga_err "No hay token. Ejecuta: ./taiga-auth.sh"
    return 1
  fi

  local payload
  payload=$(python3 -c "
import json
print(json.dumps({'priority': int(sys.argv[1])}))
" "${priority_id}")

  local response
  response=$(taiga_api "PATCH" "/tasks/${task_id}" "${payload}")

  local error_msg
  error_msg=$(taiga_json_field "${response}" "detail")
  if [[ -n "${error_msg}" ]]; then
    taiga_err "Error al establecer prioridad de tarea ${task_id}: ${error_msg}"
    return 1
  fi

  taiga_ok "Prioridad de tarea ${task_id} establecida a ${priority_id}"
}

# =============================================================================
# Establecer severidad de una tarea
# Uso: taiga-tasks.sh severity <task_id> <severity_id>
# =============================================================================
cmd_severity() {
  local task_id="$1"
  local severity_id="$2"

  taiga_check_deps || return 1

  local token
  token="$(get_token)"
  if [[ -z "${token}" ]]; then
    taiga_err "No hay token. Ejecuta: ./taiga-auth.sh"
    return 1
  fi

  local payload
  payload=$(python3 -c "
import json
print(json.dumps({'severity': int(sys.argv[1])}))
" "${severity_id}")

  local response
  response=$(taiga_api "PATCH" "/tasks/${task_id}" "${payload}")

  local error_msg
  error_msg=$(taiga_json_field "${response}" "detail")
  if [[ -n "${error_msg}" ]]; then
    taiga_err "Error al establecer severidad de tarea ${task_id}: ${error_msg}"
    return 1
  fi

  taiga_ok "Severidad de tarea ${task_id} establecida a ${severity_id}"
}

# =============================================================================
# Eliminar tarea
# Uso: taiga-tasks.sh delete <task_id>
# =============================================================================
cmd_delete() {
  local task_id="$1"

  taiga_check_deps || return 1

  local token
  token="$(get_token)"
  if [[ -z "${token}" ]]; then
    taiga_err "No hay token. Ejecuta: ./taiga-auth.sh"
    return 1
  fi

  local response
  response=$(taiga_api "DELETE" "/tasks/${task_id}")

  local error_msg
  error_msg=$(taiga_json_field "${response}" "detail")
  if [[ -n "${error_msg}" ]]; then
    taiga_err "Error al eliminar tarea ${task_id}: ${error_msg}"
    return 1
  fi

  taiga_ok "Tarea ${task_id} eliminada"
}

# =============================================================================
# Dispatcher
# =============================================================================
command="${1:-}"
shift || true

case "${command}" in
  create)
    cmd_create "$@"
    ;;
  list)
    cmd_list "$@"
    ;;
  get)
    cmd_get "$@"
    ;;
  update)
    cmd_update "$@"
    ;;
  assign)
    cmd_assign "$@"
    ;;
  status)
    cmd_status "$@"
    ;;
  comment)
    cmd_comment "$@"
    ;;
  tag-add)
    cmd_tag_add "$@"
    ;;
  priority)
    cmd_priority "$@"
    ;;
  severity)
    cmd_severity "$@"
    ;;
  delete)
    cmd_delete "$@"
    ;;
  *)
    echo "Uso: $0 {create|list|get|update|assign|status|comment|tag-add|priority|severity|delete} [args...]"
    echo ""
    echo "Comandos:"
    echo "  create     <subject> [description] [user_story_id] [project_id]"
    echo "  list       [project_id] [status_id] [assigned_to]"
    echo "  get        <task_id>"
    echo "  update     <task_id> <field> <value>"
    echo "  assign     <task_id> <user_id>"
    echo "  status     <task_id> <status_id>"
    echo "  comment    <task_id> <text>"
    echo "  tag-add    <task_id> <tag_name>"
    echo "  priority   <task_id> <priority_id>"
    echo "  severity   <task_id> <severity_id>"
    echo "  delete     <task_id>"
    echo ""
    echo "Ejemplo completo de flujo:"
    echo "  $0 create 'Implementar API' 'Descripción de la tarea' '' 1"
    echo "  $0 assign 42 7"
    echo "  $0 status 42 3"
    echo "  $0 tag-add 42 'urgente'"
    echo "  $0 priority 42 2"
    echo "  $0 comment 42 'Hecho un cambio importante'"
    exit 1
    ;;
esac