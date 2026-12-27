#!/usr/bin/env bash
# =============================================================================
# taiga-users.sh - Gestión de usuarios y membresías en Taiga
# Operaciones: listar usuarios, obtener, añadir membresía, listar membresías,
#              crear usuario vía Django shell
# =============================================================================

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck disable=SC1090
source "${SCRIPT_DIR}/taiga-lib.sh"

cmd_list() {
  taiga_check_deps || return 1
  local token
  token="$(get_token)"
  if [[ -z "${token}" ]]; then
    taiga_err "No hay token. Ejecuta: ./taiga-auth.sh"
    return 1
  fi

  local response
  response=$(taiga_api "GET" "/users")

  local count
  count=$(taiga_json_count "${response}")
  taiga_ok "Usuarios encontrados: ${count}"
  echo "${response}" | python3 -m json.tool 2>/dev/null || echo "${response}"
}

cmd_get() {
  local user_id="$1"

  taiga_check_deps || return 1
  local token
  token="$(get_token)"
  if [[ -z "${token}" ]]; then
    taiga_err "No hay token. Ejecuta: ./taiga-auth.sh"
    return 1
  fi

  local response
  response=$(taiga_api "GET" "/users/${user_id}")

  local error_msg
  error_msg=$(taiga_json_field "${response}" "detail")
  if [[ -n "${error_msg}" ]]; then
    taiga_err "Error al obtener usuario ${user_id}: ${error_msg}"
    return 1
  fi

  echo "${response}" | python3 -m json.tool 2>/dev/null || echo "${response}"
}

cmd_add_membership() {
  local user_id="$1"
  local project_id="${2:-${TAIGA_PROJECT_ID}}"
  local role_id="${3:-1}"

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
print(json.dumps({
    'user': int(sys.argv[1]),
    'project': int(sys.argv[2]),
    'role': int(sys.argv[3]) if len(sys.argv) > 3 else 1,
    'username': sys.argv[1]
}))
" "${user_id}" "${project_id}" "${role_id}")

  local response
  response=$(taiga_api "POST" "/memberships" "${payload}")

  local error_msg
  error_msg=$(taiga_json_field "${response}" "detail")
  if [[ -n "${error_msg}" ]]; then
    taiga_err "Error al añadir membresía: ${error_msg}"
    return 1
  fi

  taiga_ok "Usuario ${user_id} añadido al proyecto ${project_id} (rol: ${role_id})"
}

cmd_list_memberships() {
  local project_id="${1:-${TAIGA_PROJECT_ID}}"

  taiga_check_deps || return 1
  local token
  token="$(get_token)"
  if [[ -z "${token}" ]]; then
    taiga_err "No hay token. Ejecuta: ./taiga-auth.sh"
    return 1
  fi

  local response
  response=$(taiga_api "GET" "/memberships?project=${project_id}")

  local count
  count=$(taiga_json_count "${response}")
  taiga_ok "Membresías encontradas: ${count}"
  echo "${response}" | python3 -m json.tool 2>/dev/null || echo "${response}"
}

cmd_create_shell() {
  local username="$1"
  local email="$2"
  local password="$3"
  local first_name="${4:-}"
  local last_name="${5:-}"

  taiga_check_deps || return 1

  local script
  script=$(python3 -c "
import sys
username = sys.argv[1]
email = sys.argv[2]
password = sys.argv[3]
first_name = sys.argv[4] if len(sys.argv) > 4 else ''
last_name = sys.argv[5] if len(sys.argv) > 5 else ''
print(f'''
from django.contrib.auth.models import User
from taiga.users.models import UserProfile

user = User.objects.create_user(
    username='{username}',
    email='{email}',
    password='{password}'
)
user.first_name = '{first_name}'
user.last_name = '{last_name}'
user.save()

profile = UserProfile.objects.create(user=user)
print(f'Usuario creado: ID={{user.id}}, username={{user.username}}, email={{user.email}}')
''')
" "${username}" "${email}" "${password}" "${first_name}" "${last_name}")

  taiga_warn "Crear usuario vía Django shell (POST /users retorna 405)"
  taiga_log "Ejecuta en el contenedor taiga-back:"
  taiga_log "  docker exec -it taiga-back python manage.py shell"
  taiga_log ""
  taiga_log "Y pega el siguiente script:"
  echo "${script}"
}

command="${1:-}"
shift || true

case "${command}" in
  list) cmd_list "$@" ;;
  get) cmd_get "$@" ;;
  add-membership) cmd_add_membership "$@" ;;
  list-memberships) cmd_list_memberships "$@" ;;
  create-shell) cmd_create_shell "$@" ;;
  *)
    echo "Uso: $0 {list|get|add-membership|list-memberships|create-shell} [args...]"
    echo ""
    echo "Comandos:"
    echo "  list                     - Listar todos los usuarios"
    echo "  get      <user_id>       - Obtener detalles de un usuario"
    echo "  add-membership <user_id> [project_id] [role_id]  - Añadir usuario a proyecto"
    echo "  list-memberships [project_id]  - Listar membresías de un proyecto"
    echo "  create-shell <username> <email> <password> [first_name] [last_name]  - Crear usuario vía Django shell"
    echo ""
    echo "Ejemplo:"
    echo "  $0 add-membership 7 1 1"
    exit 1
    ;;
esac