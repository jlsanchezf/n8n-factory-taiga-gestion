#!/usr/bin/env bash
# =============================================================================
# taiga-user-stories.sh - Gestión de User Stories en Taiga
# Operaciones: crear, listar, obtener, modificar, asignar, cambiar estado,
#              comentar, añadir tags, prioridad, severidad, eliminar
# =============================================================================

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck disable=SC1090
source "${SCRIPT_DIR}/taiga-lib.sh"

# =============================================================================
# Crear user story
# Uso: taiga-user-stories.sh create <subject> [description] [project_id]
# =============================================================================
cmd_create() {
  local subject="$1"
  local description="${2:-}"
  local project_id="${3:-${TAIGA_PROJECT_ID}}"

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
print(json.dumps(data))
" "${subject}" "${project_id}" "${description}")

  local response
  response=$(taiga_api "POST" "/user-stories" "${payload}")

  local us_id
  us_id=$(taiga_json_id "${response}")

  if [[ -n "${us_id}" ]]; then
    taiga_ok "User Story creada exitosamente (ID: ${us_id})"
    echo "${response}" | python3 -m json.tool 2>/dev/null || echo "${response}"
  else
    taiga_err "Error al crear User Story"
    echo "${response}"
    return 1
  fi
}

# =============================================================================
# Listar user stories
# Uso: taiga-user-stories.sh list [project_id] [status_id] [assigned_to]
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

  local endpoint="/user-stories?project=${project_id}"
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
  taiga_ok "User Stories encontradas: ${count}"
  echo "${response}" | python3 -m json.tool 2>/dev/null || echo "${response}"
}

# =============================================================================
# Obtener detalles de una user story
# Uso: taiga-user-stories.sh get <us_id>
# =============================================================================
cmd_get() {
  local us_id="$1"

  taiga_check_deps || return 1

  local token
  token="$(get_token)"
  if [[ -z "${token}" ]]; then
    taiga_err "No hay token. Ejecuta: ./taiga-auth.sh"
    return 1
  fi

  local response
  response=$(taiga_api "GET" "/user-stories/${us_id}")

  local error_msg
  error_msg=$(taiga_json_field "${response}" "detail")
  if [[ -n "${error_msg}" ]]; then
    taiga_err "Error al obtener US ${us_id}: ${error_msg}"
    return 1
  fi

  echo "${response}" | python3 -m json.tool 2>/dev/null || echo "${response}"
}

# =============================================================================
# Actualizar campo de una user story
# Uso: taiga-user-stories.sh update <us_id> <field> <value>
# =============================================================================
cmd_update() {
  local us_id="$1"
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
  response=$(taiga_api "PATCH" "/user-stories/${us_id}" "${payload}")

  local error_msg
  error_msg=$(taiga_json_field "${response}" "detail")
  if [[ -n "${error_msg}" ]]; then
    taiga_err "Error al actualizar US ${us_id}: ${error_msg}"
    return 1
  fi

  taiga_ok "US ${us_id} actualizada: ${field}=${value}"
}

# =============================================================================
# Asignar usuario a una user story
# Uso: taiga-user-stories.sh assign <us_id> <user_id>
# =============================================================================
cmd_assign() {
  local us_id="$1"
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
import json
print(json.dumps({'assigned_to': int(sys.argv[1])}))
" "${user_id}")

  local response
  response=$(taiga_api "PATCH" "/user-stories/${us_id}" "${payload}")

  local error_msg
  error_msg=$(taiga_json_field "${response}" "detail")
  if [[ -n "${error_msg}" ]]; then
    taiga_err "Error al asignar US ${us_id}: ${error_msg}"
    return 1
  fi

  taiga_ok "US ${us_id} asignada a usuario ${user_id}"
}

# =============================================================================
# Cambiar estado de una user story
# Uso: taiga-user-stories.sh status <us_id> <status_id>
# =============================================================================
cmd_status() {
  local us_id="$1"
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
import json
print(json.dumps({'status': int(sys.argv[1])}))
" "${status_id}")

  local response
  response=$(taiga_api "PATCH" "/user-stories/${us_id}" "${payload}")

  local error_msg
  error_msg=$(taiga_json_field "${response}" "detail")
  if [[ -n "${error_msg}" ]]; then
    taiga_err "Error al cambiar estado de US ${us_id}: ${error_msg}"
    return 1
  fi

  taiga_ok "Estado de US ${us_id} cambiado a ${status_id}"
}

# =============================================================================
# Añadir comentario a una user story
# Uso: taiga-user-stories.sh comment <us_id> <text>
# =============================================================================
cmd_comment() {
  local us_id="$1"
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
  response=$(taiga_api "POST" "/user-stories/${us_id}/comments" "${payload}")

  local error_msg
  error_msg=$(taiga_json_field "${response}" "detail")
  if [[ -n "${error_msg}" ]]; then
    taiga_err "Error al añadir comentario a US ${us_id}: ${error_msg}"
    return 1
  fi

  taiga_ok "Comentario añadido a US ${us_id}"
}

# =============================================================================
# Establecer prioridad de una user story
# Uso: taiga-user-stories.sh priority <us_id> <priority_id>
# =============================================================================
cmd_priority() {
  local us_id="$1"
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
  response=$(taiga_api "PATCH" "/user-stories/${us_id}" "${payload}")

  local error_msg
  error_msg=$(taiga_json_field "${response}" "detail")
  if [[ -n "${error_msg}" ]]; then
    taiga_err "Error al establecer prioridad de US ${us_id}: ${error_msg}"
    return 1
  fi

  taiga_ok "Prioridad de US ${us_id} establecida a ${priority_id}"
}

# =============================================================================
# Establecer severidad de una user story
# Uso: taiga-user-stories.sh severity <us_id> <severity_id>
# =============================================================================
cmd_severity() {
  local us_id="$1"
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
  response=$(taiga_api "PATCH" "/user-stories/${us_id}" "${payload}")

  local error_msg
  error_msg=$(taiga_json_field "${response}" "detail")
  if [[ -n "${error_msg}" ]]; then
    taiga_err "Error al establecer severidad de US ${us_id}: ${error_msg}"
    return 1
  fi

  taiga_ok "Severidad de US ${us_id} establecida a ${severity_id}"
}

# =============================================================================
# Eliminar user story
# Uso: taiga-user-stories.sh delete <us_id>
# =============================================================================
cmd_delete() {
  local us_id="$1"

  taiga_check_deps || return 1

  local token
  token="$(get_token)"
  if [[ -z "${token}" ]]; then
    taiga_err "No hay token. Ejecuta: ./taiga-auth.sh"
    return 1
  fi

  local response
  response=$(taiga_api "DELETE" "/user-stories/${us_id}")

  local error_msg
  error_msg=$(taiga_json_field "${response}" "detail")
  if [[ -n "${error_msg}" ]]; then
    taiga_err "Error al eliminar US ${us_id}: ${error_msg}"
    return 1
  fi

  taiga_ok "US ${us_id} eliminada"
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
    echo "Uso: $0 {create|list|get|update|assign|status|comment|priority|severity|delete} [args...]"
    echo ""
    echo "Comandos:"
    echo "  create     <subject> [description] [project_id]"
    echo "  list       [project_id] [status_id] [assigned_to]"
    echo "  get        <us_id>"
    echo "  update     <us_id> <field> <value>"
    echo "  assign     <us_id> <user_id>"
    echo "  status     <us_id> <status_id>"
    echo "  comment    <us_id> <text>"
    echo "  priority   <us_id> <priority_id>"
    echo "  severity   <us_id> <severity_id>"
    echo "  delete     <us_id>"
    echo ""
    echo "Ejemplo:"
    echo "  $0 create 'Implementar login' 'Historia de usuario para login' 1"
    echo "  $0 assign 10 7"
    echo "  $0 status 10 3"
    exit 1
    ;;
esac