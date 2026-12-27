#!/usr/bin/env bash
# =============================================================================
# taiga-projects.sh - Gestión de proyectos, milestones y versiones en Taiga
# Operaciones: crear, listar, obtener, modificar, eliminar proyectos;
#              crear, listar milestones; crear, listar versiones
# =============================================================================

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck disable=SC1090
source "${SCRIPT_DIR}/taiga-lib.sh"

cmd_create() {
  local name="$1"
  local description="${2:-}"
  local slug="${3:-}"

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
    'description': sys.argv[2] if len(sys.argv) > 2 else ''
}
if len(sys.argv) > 3 and sys.argv[3]:
    data['slug'] = sys.argv[3]
print(json.dumps(data))
" "${name}" "${description}" "${slug}")

  local response
  response=$(taiga_api "POST" "/projects" "${payload}")

  local project_id
  project_id=$(taiga_json_id "${response}")

  if [[ -n "${project_id}" ]]; then
    taiga_ok "Proyecto creado exitosamente (ID: ${project_id})"
    echo "${response}" | python3 -m json.tool 2>/dev/null || echo "${response}"
  else
    taiga_err "Error al crear proyecto"
    echo "${response}"
    return 1
  fi
}

cmd_list() {
  taiga_check_deps || return 1
  local token
  token="$(get_token)"
  if [[ -z "${token}" ]]; then
    taiga_err "No hay token. Ejecuta: ./taiga-auth.sh"
    return 1
  fi

  local response
  response=$(taiga_api "GET" "/projects")

  local count
  count=$(taiga_json_count "${response}")
  taiga_ok "Proyectos encontrados: ${count}"
  echo "${response}" | python3 -m json.tool 2>/dev/null || echo "${response}"
}

cmd_get() {
  local project_id="$1"

  taiga_check_deps || return 1
  local token
  token="$(get_token)"
  if [[ -z "${token}" ]]; then
    taiga_err "No hay token. Ejecuta: ./taiga-auth.sh"
    return 1
  fi

  local response
  response=$(taiga_api "GET" "/projects/${project_id}")

  local error_msg
  error_msg=$(taiga_json_field "${response}" "detail")
  if [[ -n "${error_msg}" ]]; then
    taiga_err "Error al obtener proyecto ${project_id}: ${error_msg}"
    return 1
  fi

  echo "${response}" | python3 -m json.tool 2>/dev/null || echo "${response}"
}

cmd_update() {
  local project_id="$1"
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
  response=$(taiga_api "PATCH" "/projects/${project_id}" "${payload}")

  local error_msg
  error_msg=$(taiga_json_field "${response}" "detail")
  if [[ -n "${error_msg}" ]]; then
    taiga_err "Error al actualizar proyecto ${project_id}: ${error_msg}"
    return 1
  fi

  taiga_ok "Proyecto ${project_id} actualizado: ${field}=${value}"
}

# =============================================================================
# Milestones
# =============================================================================

cmd_milestone_create() {
  local name="$1"
  local project_id="${2:-${TAIGA_PROJECT_ID}}"
  local estimated_start="${3:-}"
  local estimated_finish="${4:-}"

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
    'project': int(sys.argv[2])
}
if len(sys.argv) > 3 and sys.argv[3]:
    data['estimated_start'] = sys.argv[3]
if len(sys.argv) > 4 and sys.argv[4]:
    data['estimated_finish'] = sys.argv[4]
print(json.dumps(data))
" "${name}" "${project_id}" "${estimated_start}" "${estimated_finish}")

  local response
  response=$(taiga_api "POST" "/milestones" "${payload}")

  local milestone_id
  milestone_id=$(taiga_json_id "${response}")

  if [[ -n "${milestone_id}" ]]; then
    taiga_ok "Milestone creado exitosamente (ID: ${milestone_id})"
    echo "${response}" | python3 -m json.tool 2>/dev/null || echo "${response}"
  else
    taiga_err "Error al crear milestone"
    echo "${response}"
    return 1
  fi
}

cmd_milestone_list() {
  local project_id="${1:-${TAIGA_PROJECT_ID}}"

  taiga_check_deps || return 1
  local token
  token="$(get_token)"
  if [[ -z "${token}" ]]; then
    taiga_err "No hay token. Ejecuta: ./taiga-auth.sh"
    return 1
  fi

  local response
  response=$(taiga_api "GET" "/milestones?project=${project_id}")

  local count
  count=$(taiga_json_count "${response}")
  taiga_ok "Milestones encontrados: ${count}"
  echo "${response}" | python3 -m json.tool 2>/dev/null || echo "${response}"
}

# =============================================================================
# Versiones
# =============================================================================

cmd_version_create() {
  local name="$1"
  local project_id="${2:-${TAIGA_PROJECT_ID}}"
  local description="${3:-}"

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
    'project': int(sys.argv[2]),
    'description': sys.argv[3] if len(sys.argv) > 3 else ''
}
print(json.dumps(data))
" "${name}" "${project_id}" "${description}")

  local response
  response=$(taiga_api "POST" "/versions" "${payload}")

  local version_id
  version_id=$(taiga_json_id "${response}")

  if [[ -n "${version_id}" ]]; then
    taiga_ok "Versión creada exitosamente (ID: ${version_id})"
    echo "${response}" | python3 -m json.tool 2>/dev/null || echo "${response}"
  else
    taiga_err "Error al crear versión"
    echo "${response}"
    return 1
  fi
}

cmd_version_list() {
  local project_id="${1:-${TAIGA_PROJECT_ID}}"

  taiga_check_deps || return 1
  local token
  token="$(get_token)"
  if [[ -z "${token}" ]]; then
    taiga_err "No hay token. Ejecuta: ./taiga-auth.sh"
    return 1
  fi

  local response
  response=$(taiga_api "GET" "/versions?project=${project_id}")

  local count
  count=$(taiga_json_count "${response}")
  taiga_ok "Versiones encontradas: ${count}"
  echo "${response}" | python3 -m json.tool 2>/dev/null || echo "${response}"
}

command="${1:-}"
shift || true

case "${command}" in
  create) cmd_create "$@" ;;
  list) cmd_list "$@" ;;
  get) cmd_get "$@" ;;
  update) cmd_update "$@" ;;
  milestone-create) cmd_milestone_create "$@" ;;
  milestone-list) cmd_milestone_list "$@" ;;
  version-create) cmd_version_create "$@" ;;
  version-list) cmd_version_list "$@" ;;
  *)
    echo "Uso: $0 {create|list|get|update|milestone-create|milestone-list|version-create|version-list} [args...]"
    echo ""
    echo "Comandos proyectos:"
    echo "  create   <name> [description] [slug]"
    echo "  list"
    echo "  get      <project_id>"
    echo "  update   <project_id> <field> <value>"
    echo ""
    echo "Comandos milestones:"
    echo "  milestone-create <name> [project_id] [estimated_start] [estimated_finish]"
    echo "  milestone-list   [project_id]"
    echo ""
    echo "Comandos versiones:"
    echo "  version-create <name> [project_id] [description]"
    echo "  version-list   [project_id]"
    echo ""
    echo "Ejemplo:"
    echo "  $0 milestone-create 'Sprint 1' 1 '2026-01-01' '2026-01-15'"
    exit 1
    ;;
esac