#!/usr/bin/env bash
# =============================================================================
# taiga-issues.sh - Gestión de Issues en Taiga
# Operaciones: crear, listar, obtener, modificar, asignar, cambiar estado,
#              comentar, añadir tags, prioridad, severidad, eliminar
# =============================================================================

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck disable=SC1090
source "${SCRIPT_DIR}/taiga-lib.sh"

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
  response=$(taiga_api "POST" "/issues" "${payload}")

  local issue_id
  issue_id=$(taiga_json_id "${response}")

  if [[ -n "${issue_id}" ]]; then
    taiga_ok "Issue creado exitosamente (ID: ${issue_id})"
    echo "${response}" | python3 -m json.tool 2>/dev/null || echo "${response}"
  else
    taiga_err "Error al crear Issue"
    echo "${response}"
    return 1
  fi
}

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

  local endpoint="/issues?project=${project_id}"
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
  taiga_ok "Issues encontrados: ${count}"
  echo "${response}" | python3 -m json.tool 2>/dev/null || echo "${response}"
}

cmd_get() {
  local issue_id="$1"

  taiga_check_deps || return 1
  local token
  token="$(get_token)"
  if [[ -z "${token}" ]]; then
    taiga_err "No hay token. Ejecuta: ./taiga-auth.sh"
    return 1
  fi

  local response
  response=$(taiga_api "GET" "/issues/${issue_id}")

  local error_msg
  error_msg=$(taiga_json_field "${response}" "detail")
  if [[ -n "${error_msg}" ]]; then
    taiga_err "Error al obtener Issue ${issue_id}: ${error_msg}"
    return 1
  fi

  echo "${response}" | python3 -m json.tool 2>/dev/null || echo "${response}"
}

cmd_update() {
  local issue_id="$1"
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
  response=$(taiga_api "PATCH" "/issues/${issue_id}" "${payload}")

  local error_msg
  error_msg=$(taiga_json_field "${response}" "detail")
  if [[ -n "${error_msg}" ]]; then
    taiga_err "Error al actualizar Issue ${issue_id}: ${error_msg}"
    return 1
  fi

  taiga_ok "Issue ${issue_id} actualizado: ${field}=${value}"
}

cmd_assign() {
  local issue_id="$1"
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
  response=$(taiga_api "PATCH" "/issues/${issue_id}" "${payload}")

  local error_msg
  error_msg=$(taiga_json_field "${response}" "detail")
  if [[ -n "${error_msg}" ]]; then
    taiga_err "Error al asignar Issue ${issue_id}: ${error_msg}"
    return 1
  fi

  taiga_ok "Issue ${issue_id} asignado a usuario ${user_id}"
}

cmd_status() {
  local issue_id="$1"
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
  response=$(taiga_api "PATCH" "/issues/${issue_id}" "${payload}")

  local error_msg
  error_msg=$(taiga_json_field "${response}" "detail")
  if [[ -n "${error_msg}" ]]; then
    taiga_err "Error al cambiar estado de Issue ${issue_id}: ${error_msg}"
    return 1
  fi

  taiga_ok "Estado de Issue ${issue_id} cambiado a ${status_id}"
}

cmd_comment() {
  local issue_id="$1"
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
  response=$(taiga_api "POST" "/issues/${issue_id}/comments" "${payload}")

  local error_msg
  error_msg=$(taiga_json_field "${response}" "detail")
  if [[ -n "${error_msg}" ]]; then
    taiga_err "Error al añadir comentario a Issue ${issue_id}: ${error_msg}"
    return 1
  fi

  taiga_ok "Comentario añadido a Issue ${issue_id}"
}

cmd_priority() {
  local issue_id="$1"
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
  response=$(taiga_api "PATCH" "/issues/${issue_id}" "${payload}")

  local error_msg
  error_msg=$(taiga_json_field "${response}" "detail")
  if [[ -n "${error_msg}" ]]; then
    taiga_err "Error al establecer prioridad de Issue ${issue_id}: ${error_msg}"
    return 1
  fi

  taiga_ok "Prioridad de Issue ${issue_id} establecida a ${priority_id}"
}

cmd_severity() {
  local issue_id="$1"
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
  response=$(taiga_api "PATCH" "/issues/${issue_id}" "${payload}")

  local error_msg
  error_msg=$(taiga_json_field "${response}" "detail")
  if [[ -n "${error_msg}" ]]; then
    taiga_err "Error al establecer severidad de Issue ${issue_id}: ${error_msg}"
    return 1
  fi

  taiga_ok "Severidad de Issue ${issue_id} establecida a ${severity_id}"
}

cmd_delete() {
  local issue_id="$1"

  taiga_check_deps || return 1
  local token
  token="$(get_token)"
  if [[ -z "${token}" ]]; then
    taiga_err "No hay token. Ejecuta: ./taiga-auth.sh"
    return 1
  fi

  local response
  response=$(taiga_api "DELETE" "/issues/${issue_id}")

  local error_msg
  error_msg=$(taiga_json_field "${response}" "detail")
  if [[ -n "${error_msg}" ]]; then
    taiga_err "Error al eliminar Issue ${issue_id}: ${error_msg}"
    return 1
  fi

  taiga_ok "Issue ${issue_id} eliminado"
}

command="${1:-}"
shift || true

case "${command}" in
  create) cmd_create "$@" ;;
  list) cmd_list "$@" ;;
  get) cmd_get "$@" ;;
  update) cmd_update "$@" ;;
  assign) cmd_assign "$@" ;;
  status) cmd_status "$@" ;;
  comment) cmd_comment "$@" ;;
  priority) cmd_priority "$@" ;;
  severity) cmd_severity "$@" ;;
  delete) cmd_delete "$@" ;;
  *)
    echo "Uso: $0 {create|list|get|update|assign|status|comment|priority|severity|delete} [args...]"
    echo ""
    echo "Comandos:"
    echo "  create     <subject> [description] [project_id]"
    echo "  list       [project_id] [status_id] [assigned_to]"
    echo "  get        <issue_id>"
    echo "  update     <issue_id> <field> <value>"
    echo "  assign     <issue_id> <user_id>"
    echo "  status     <issue_id> <status_id>"
    echo "  comment    <issue_id> <text>"
    echo "  priority   <issue_id> <priority_id>"
    echo "  severity   <issue_id> <severity_id>"
    echo "  delete     <issue_id>"
    exit 1
    ;;
esac