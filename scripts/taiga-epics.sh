#!/usr/bin/env bash
# =============================================================================
# taiga-epics.sh - Gestión de Epics en Taiga
# Operaciones: crear, listar, obtener, modificar, cambiar estado, eliminar
# =============================================================================

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck disable=SC1090
source "${SCRIPT_DIR}/taiga-lib.sh"

cmd_create() {
  local name="$1"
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
" "${name}" "${project_id}" "${description}")

  local response
  response=$(taiga_api "POST" "/epics" "${payload}")

  local epic_id
  epic_id=$(taiga_json_id "${response}")

  if [[ -n "${epic_id}" ]]; then
    taiga_ok "Epic creado exitosamente (ID: ${epic_id})"
    echo "${response}" | python3 -m json.tool 2>/dev/null || echo "${response}"
  else
    taiga_err "Error al crear Epic"
    echo "${response}"
    return 1
  fi
}

cmd_list() {
  local project_id="${1:-${TAIGA_PROJECT_ID}}"

  taiga_check_deps || return 1
  local token
  token="$(get_token)"
  if [[ -z "${token}" ]]; then
    taiga_err "No hay token. Ejecuta: ./taiga-auth.sh"
    return 1
  fi

  local response
  response=$(taiga_api "GET" "/epics?project=${project_id}")

  local count
  count=$(taiga_json_count "${response}")
  taiga_ok "Epics encontrados: ${count}"
  echo "${response}" | python3 -m json.tool 2>/dev/null || echo "${response}"
}

cmd_get() {
  local epic_id="$1"

  taiga_check_deps || return 1
  local token
  token="$(get_token)"
  if [[ -z "${token}" ]]; then
    taiga_err "No hay token. Ejecuta: ./taiga-auth.sh"
    return 1
  fi

  local response
  response=$(taiga_api "GET" "/epics/${epic_id}")

  local error_msg
  error_msg=$(taiga_json_field "${response}" "detail")
  if [[ -n "${error_msg}" ]]; then
    taiga_err "Error al obtener Epic ${epic_id}: ${error_msg}"
    return 1
  fi

  echo "${response}" | python3 -m json.tool 2>/dev/null || echo "${response}"
}

cmd_update() {
  local epic_id="$1"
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
  response=$(taiga_api "PATCH" "/epics/${epic_id}" "${payload}")

  local error_msg
  error_msg=$(taiga_json_field "${response}" "detail")
  if [[ -n "${error_msg}" ]]; then
    taiga_err "Error al actualizar Epic ${epic_id}: ${error_msg}"
    return 1
  fi

  taiga_ok "Epic ${epic_id} actualizado: ${field}=${value}"
}

cmd_status() {
  local epic_id="$1"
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
  response=$(taiga_api "PATCH" "/epics/${epic_id}" "${payload}")

  local error_msg
  error_msg=$(taiga_json_field "${response}" "detail")
  if [[ -n "${error_msg}" ]]; then
    taiga_err "Error al cambiar estado de Epic ${epic_id}: ${error_msg}"
    return 1
  fi

  taiga_ok "Estado de Epic ${epic_id} cambiado a ${status_id}"
}

cmd_delete() {
  local epic_id="$1"

  taiga_check_deps || return 1
  local token
  token="$(get_token)"
  if [[ -z "${token}" ]]; then
    taiga_err "No hay token. Ejecuta: ./taiga-auth.sh"
    return 1
  fi

  local response
  response=$(taiga_api "DELETE" "/epics/${epic_id}")

  local error_msg
  error_msg=$(taiga_json_field "${response}" "detail")
  if [[ -n "${error_msg}" ]]; then
    taiga_err "Error al eliminar Epic ${epic_id}: ${error_msg}"
    return 1
  fi

  taiga_ok "Epic ${epic_id} eliminado"
}

command="${1:-}"
shift || true

case "${command}" in
  create) cmd_create "$@" ;;
  list) cmd_list "$@" ;;
  get) cmd_get "$@" ;;
  update) cmd_update "$@" ;;
  status) cmd_status "$@" ;;
  delete) cmd_delete "$@" ;;
  *)
    echo "Uso: $0 {create|list|get|update|status|delete} [args...]"
    echo ""
    echo "Comandos:"
    echo "  create   <name> [description] [project_id]"
    echo "  list     [project_id]"
    echo "  get      <epic_id>"
    echo "  update   <epic_id> <field> <value>"
    echo "  status   <epic_id> <status_id>"
    echo "  delete   <epic_id>"
    exit 1
    ;;
esac