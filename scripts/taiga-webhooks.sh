#!/usr/bin/env bash
# =============================================================================
# taiga-webhooks.sh - Gestión de webhooks en Taiga
# Operaciones: crear, listar, obtener, eliminar, probar
# =============================================================================

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck disable=SC1090
source "${SCRIPT_DIR}/taiga-lib.sh"

cmd_create() {
  local name="$1"
  local url="$2"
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
print(json.dumps({
    'name': sys.argv[1],
    'url': sys.argv[2],
    'project': int(sys.argv[3]) if len(sys.argv) > 3 else 1
}))
" "${name}" "${url}" "${project_id}")

  local response
  response=$(taiga_api "POST" "/webhooks" "${payload}")

  local webhook_id
  webhook_id=$(taiga_json_id "${response}")

  if [[ -n "${webhook_id}" ]]; then
    taiga_ok "Webhook creado exitosamente (ID: ${webhook_id})"
    echo "${response}" | python3 -m json.tool 2>/dev/null || echo "${response}"
  else
    taiga_err "Error al crear webhook"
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
  response=$(taiga_api "GET" "/webhooks?project=${project_id}")

  local count
  count=$(taiga_json_count "${response}")
  taiga_ok "Webhooks encontrados: ${count}"
  echo "${response}" | python3 -m json.tool 2>/dev/null || echo "${response}"
}

cmd_get() {
  local webhook_id="$1"

  taiga_check_deps || return 1
  local token
  token="$(get_token)"
  if [[ -z "${token}" ]]; then
    taiga_err "No hay token. Ejecuta: ./taiga-auth.sh"
    return 1
  fi

  local response
  response=$(taiga_api "GET" "/webhooks/${webhook_id}")

  local error_msg
  error_msg=$(taiga_json_field "${response}" "detail")
  if [[ -n "${error_msg}" ]]; then
    taiga_err "Error al obtener webhook ${webhook_id}: ${error_msg}"
    return 1
  fi

  echo "${response}" | python3 -m json.tool 2>/dev/null || echo "${response}"
}

cmd_delete() {
  local webhook_id="$1"

  taiga_check_deps || return 1
  local token
  token="$(get_token)"
  if [[ -z "${token}" ]]; then
    taiga_err "No hay token. Ejecuta: ./taiga-auth.sh"
    return 1
  fi

  local response
  response=$(taiga_api "DELETE" "/webhooks/${webhook_id}")

  local error_msg
  error_msg=$(taiga_json_field "${response}" "detail")
  if [[ -n "${error_msg}" ]]; then
    taiga_err "Error al eliminar webhook ${webhook_id}: ${error_msg}"
    return 1
  fi

  taiga_ok "Webhook ${webhook_id} eliminado"
}

cmd_test() {
  local url="$1"
  local payload="${2:-'{\"test\":\"webhook\"}'}"

  taiga_log "Enviando webhook de prueba a: ${url}"

  local response
  response=$(curl -s -X POST "${url}" \
    -H "Content-Type: application/json" \
    -d "${payload}" 2>/dev/null)

  echo "${response}"
}

command="${1:-}"
shift || true

case "${command}" in
  create) cmd_create "$@" ;;
  list) cmd_list "$@" ;;
  get) cmd_get "$@" ;;
  delete) cmd_delete "$@" ;;
  test) cmd_test "$@" ;;
  *)
    echo "Uso: $0 {create|list|get|delete|test} [args...]"
    echo ""
    echo "Comandos:"
    echo "  create   <name> <url> [project_id]"
    echo "  list     [project_id]"
    echo "  get      <webhook_id>"
    echo "  delete   <webhook_id>"
    echo "  test     <url> [payload_json]"
    echo ""
    echo "Ejemplo:"
    echo "  $0 create 'Notificaciones Telegram' 'http://127.0.0.1:5678/webhook/taiga-telegram' 1"
    exit 1
    ;;
esac