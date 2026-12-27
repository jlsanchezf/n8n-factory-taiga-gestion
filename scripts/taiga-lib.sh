#!/usr/bin/env bash
# =============================================================================
# taiga-lib.sh - Librería compartida para scripts de gestión Taiga
# Proporciona: autenticación, llamadas API, helpers de JSON y utilidades
# =============================================================================

# Cargar configuración
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_FILE="${SCRIPT_DIR}/taiga-config.env"

if [[ -f "${CONFIG_FILE}" ]]; then
  # shellcheck disable=SC1090
  source "${CONFIG_FILE}"
fi

# Configuración por defecto
TAIGA_API_URL="${TAIGA_API_URL:-http://127.0.0.1:4021/api/v1}"
TAIGA_USERNAME="${TAIGA_USERNAME:-}"
TAIGA_PASSWORD="${TAIGA_PASSWORD:-}"
TAIGA_AUTH_TYPE="${TAIGA_AUTH_TYPE:-normal}"
TAIGA_PROJECT_ID="${TAIGA_PROJECT_ID:-1}"
TAIGA_PROJECT_SLUG="${TAIGA_PROJECT_SLUG:-prueba}"
TAIGA_TOKEN_FILE="${TAIGA_TOKEN_FILE:-/tmp/taiga-token.txt}"

# Colores para salida
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

# =============================================================================
# Autenticación
# =============================================================================

taiga_auth() {
  if [[ -z "${TAIGA_USERNAME}" || -z "${TAIGA_PASSWORD}" ]]; then
    echo "ERROR: TAIGA_USERNAME y TAIGA_PASSWORD deben estar definidos en taiga-config.env" >&2
    return 1
  fi

  local response
  response=$(curl -s -X POST "${TAIGA_API_URL}/auth" \
    -H "Content-Type: application/json" \
    -d "{\"username\":\"${TAIGA_USERNAME}\",\"password\":\"${TAIGA_PASSWORD}\",\"type\":\"${TAIGA_AUTH_TYPE}\"}")

  local auth_token
  auth_token=$(echo "${response}" | python3 -c "
import sys, json
try:
    data = json.load(sys.stdin)
    print(data.get('auth_token', ''))
except Exception:
    print('')
" 2>/dev/null)

  if [[ -z "${auth_token}" ]]; then
    echo "ERROR: No se pudo obtener el auth_token." >&2
    echo "  Respuesta: ${RESPONSE}" >&2
    return 1
  fi

  echo "${auth_token}" > "${TAIGA_TOKEN_FILE}"
  chmod 600 "${TAIGA_TOKEN_FILE}"
  echo "${auth_token}"
}

get_token() {
  if [[ -f "${TAIGA_TOKEN_FILE}" ]]; then
    cat "${TAIGA_TOKEN_FILE}"
  else
    echo ""
  fi
}

# =============================================================================
# Llamadas API
# =============================================================================

taiga_api() {
  local method="$1"
  local endpoint="$2"
  local data="${3:-}"
  local token
  token="$(get_token)"

  if [[ -z "${token}" ]]; then
    echo "{\"error\":\"no_token\",\"message\":\"No hay token de autenticación. Ejecuta taiga-auth.sh primero.\"}"
    return 1
  fi

  local curl_args=(
    -s -X "${method}"
    "${TAIGA_API_URL}${endpoint}"
    -H "Authorization: Bearer ${token}"
    -H "Content-Type: application/json"
  )

  if [[ -n "${data}" ]]; then
    curl_args+=(-d "${data}")
  fi

  curl "${curl_args[@]}" 2>/dev/null
}

# =============================================================================
# Helpers de JSON
# =============================================================================

taiga_json_get() {
  local json="$1"
  local field="$2"
  echo "${json}" | python3 -c "
import sys, json
try:
    data = json.load(sys.stdin)
    val = data.get('${field}', None)
    if val is None:
        print('')
    elif isinstance(val, (list, dict)):
        print(json.dumps(val))
    else:
        print(val)
except Exception:
    print('')
" 2>/dev/null
}

taiga_json_field() {
  local json="$1"
  local field="$2"
  echo "${json}" | python3 -c "
import sys, json
try:
    data = json.load(sys.stdin)
    val = data.get('${field}', None)
    print(val if val is not None else '')
except Exception:
    print('')
" 2>/dev/null
}

taiga_json_list() {
  local json="$1"
  echo "${json}" | python3 -c "
import sys, json
try:
    data = json.load(sys.stdin)
    if isinstance(data, list):
        for item in data:
            print(json.dumps(item))
    elif isinstance(data, dict):
        for key, val in data.items():
            print(json.dumps({key: val}))
    else:
        print(json.dumps(data))
except Exception:
    print('')
" 2>/dev/null
}

taiga_json_id() {
  local json="$1"
  echo "${json}" | python3 -c "
import sys, json
try:
    data = json.load(sys.stdin)
    print(data.get('id', ''))
except Exception:
    print('')
" 2>/dev/null
}

taiga_json_count() {
  local json="$1"
  echo "${json}" | python3 -c "
import sys, json
try:
    data = json.load(sys.stdin)
    print(len(data) if isinstance(data, list) else 0)
except Exception:
    print('0')
" 2>/dev/null
}

# =============================================================================
# Utilidades de salida
# =============================================================================

taiga_log() {
  echo -e "${BLUE}[TAIGA]${NC} $1"
}

taiga_ok() {
  echo -e "${GREEN}[OK]${NC} $1"
}

taiga_err() {
  echo -e "${RED}[ERROR]${NC} $1" >&2
}

taiga_warn() {
  echo -e "${YELLOW}[WARN]${NC} $1"
}

# =============================================================================
# Verificación de dependencias
# =============================================================================

taiga_check_deps() {
  local missing=0
  for cmd in curl python3 jq; do
    if ! command -v "${cmd}" &>/dev/null; then
      taiga_err "Comando requerido no encontrado: ${cmd}"
      missing=1
    fi
  done
  if [[ ${missing} -eq 1 ]]; then
    return 1
  fi
  return 0
}