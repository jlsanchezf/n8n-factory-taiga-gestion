#!/usr/bin/env bash
# =============================================================================
# taiga-tags.sh - Gestión de etiquetas/tags en Taiga
# Operaciones: crear, listar, obtener, eliminar
# =============================================================================

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck disable=SC1090
source "${SCRIPT_DIR}/taiga-lib.sh"

cmd_create() {
  local name="$1"
  local project_id="${2:-${TAIGA_PROJECT_ID}}"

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
print(json.dumps({'name': sys.argv[1], 'project': int(sys.argv[2])}))
" "${name}" "${project_id}")

  local response
  response=$(taiga_api "POST" "/tags" "${payload}")

  local tag_id
  tag_id=$(taiga_json_id "${response}")

  if [[ -n "${tag_id}" ]]; then
    taiga_ok "Tag creado exitosamente (ID: ${tag_id}, nombre: ${name})"
    echo "${response}" | python3 -m json.tool 2>/dev/null || echo "${response}"
  else
    taiga_err "Error al crear tag"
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
  response=$(taiga_api "GET" "/tags?project=${project_id}")

  local count
  count=$(taiga_json_count "${response}")
  taiga_ok "Tags encontrados: ${count}"
  echo "${response}" | python3 -m json.tool 2>/dev/null || echo "${response}"
}

cmd_get() {
  local tag_id="$1"

  taiga_check_deps || return 1
  local token
  token="$(get_token)"
  if [[ -z "${token}" ]]; then
    taiga_err "No hay token. Ejecuta: ./taiga-auth.sh"
    return 1
  fi

  local response
  response=$(taiga_api "GET" "/tags/${tag_id}")

  local error_msg
  error_msg=$(taiga_json_field "${response}" "detail")
  if [[ -n "${error_msg}" ]]; then
    taiga_err "Error al obtener tag ${tag_id}: ${error_msg}"
    return 1
  fi

  echo "${response}" | python3 -m json.tool 2>/dev/null || echo "${response}"
}

cmd_delete() {
  local tag_id="$1"

  taiga_check_deps || return 1
  local token
  token="$(get_token)"
  if [[ -z "${token}" ]]; then
    taiga_err "No hay token. Ejecuta: ./taiga-auth.sh"
    return 1
  fi

  local response
  response=$(taiga_api "DELETE" "/tags/${tag_id}")

  local error_msg
  error_msg=$(taiga_json_field "${response}" "detail")
  if [[ -n "${error_msg}" ]]; then
    taiga_err "Error al eliminar tag ${tag_id}: ${error_msg}"
    return 1
  fi

  taiga_ok "Tag ${tag_id} eliminado"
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
    echo "  create   <name> [project_id]"
    echo "  list     [project_id]"
    echo "  get      <tag_id>"
    echo "  delete   <tag_id>"
    echo ""
    echo "Ejemplo:"
    echo "  $0 create 'urgente' 1"
    exit 1
    ;;
esac