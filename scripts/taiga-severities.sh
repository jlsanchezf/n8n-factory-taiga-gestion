#!/usr/bin/env bash
# =============================================================================
# taiga-severities.sh - Gestión de severidades en Taiga
# Operaciones: crear, listar, obtener, eliminar
# =============================================================================

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck disable=SC1090
source "${SCRIPT_DIR}/taiga-lib.sh"

cmd_create() {
  local name="$1"
  local color="${2:-}"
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
    'name': sys.argv[1],
    'project': int(sys.argv[3]) if len(sys.argv) > 3 else 1
}
if len(sys.argv) > 2 and sys.argv[2]:
    data['color'] = sys.argv[2]
print(json.dumps(data))
" "${name}" "${color}" "${project_id}")

  local response
  response=$(taiga_api "POST" "/severities" "${payload}")

  local severity_id
  severity_id=$(taiga_json_id "${response}")

  if [[ -n "${severity_id}" ]]; then
    taiga_ok "Severidad creada exitosamente (ID: ${severity_id}, nombre: ${name})"
    echo "${response}" | python3 -m json.tool 2>/dev/null || echo "${response}"
  else
    taiga_err "Error al crear severidad"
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
  response=$(taiga_api "GET" "/severities?project=${project_id}")

  local count
  count=$(taiga_json_count "${response}")
  taiga_ok "Severidades encontradas: ${count}"
  echo "${response}" | python3 -m json.tool 2>/dev/null || echo "${response}"
}

cmd_get() {
  local severity_id="$1"

  taiga_check_deps || return 1
  local token
  token="$(get_token)"
  if [[ -z "${token}" ]]; then
    taiga_err "No hay token. Ejecuta: ./taiga-auth.sh"
    return 1
  fi

  local response
  response=$(taiga_api "GET" "/severities/${severity_id}")

  local error_msg
  error_msg=$(taiga_json_field "${response}" "detail")
  if [[ -n "${error_msg}" ]]; then
    taiga_err "Error al obtener severidad ${severity_id}: ${error_msg}"
    return 1
  fi

  echo "${response}" | python3 -m json.tool 2>/dev/null || echo "${response}"
}

cmd_delete() {
  local severity_id="$1"

  taiga_check_deps || return 1
  local token
  token="$(get_token)"
  if [[ -z "${token}" ]]; then
    taiga_err "No hay token. Ejecuta: ./taiga-auth.sh"
    return 1
  fi

  local response
  response=$(taiga_api "DELETE" "/severities/${severity_id}")

  local error_msg
  error_msg=$(taiga_json_field "${response}" "detail")
  if [[ -n "${error_msg}" ]]; then
    taiga_err "Error al eliminar severidad ${severity_id}: ${error_msg}"
    return 1
  fi

  taiga_ok "Severidad ${severity_id} eliminada"
}

command="${1:-}"
shift || true

case "${command}" in
  create) cmd_create "$@" ;;
  list) cmd_list "$@" ;;
  get) cmd_get "$@" ;;
  delete) cmd_delete "$@" ;;
  *)
    echo "Uso: $0 {create|list|get|delete} [args...]"
    echo ""
    echo "Comandos:"
    echo "  create   <name> [color] [project_id]"
    echo "  list     [project_id]"
    echo "  get      <severity_id>"
    echo "  delete   <severity_id>"
    echo ""
    echo "Ejemplo:"
    echo "  $0 create 'Crítica' '#FF0000' 1"
    exit 1
    ;;
esac