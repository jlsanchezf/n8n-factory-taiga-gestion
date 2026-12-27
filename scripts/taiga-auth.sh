#!/usr/bin/env bash
# =============================================================================
# taiga-auth.sh - Autenticación contra la API de Taiga
# Obtiene y guarda el auth_token para usar en las demás operaciones
# Taiga requiere: username (email), password y type="normal"
# =============================================================================

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_FILE="${SCRIPT_DIR}/taiga-config.env"

if [[ -f "${CONFIG_FILE}" ]]; then
  # shellcheck disable=SC1090
  source "${CONFIG_FILE}"
fi

TAIGA_API_URL="${TAIGA_API_URL:-http://127.0.0.1:4021/api/v1}"
TAIGA_USERNAME="${TAIGA_USERNAME:-}"
TAIGA_PASSWORD="${TAIGA_PASSWORD:-}"
TAIGA_AUTH_TYPE="${TAIGA_AUTH_TYPE:-normal}"
TAIGA_TOKEN_FILE="${TAIGA_TOKEN_FILE:-/tmp/taiga-token.txt}"

if [[ -z "${TAIGA_USERNAME}" || -z "${TAIGA_PASSWORD}" ]]; then
  echo "ERROR: TAIGA_USERNAME y TAIGA_PASSWORD deben estar definidos en taiga-config.env" >&2
  echo "  Copia taiga-config.env.example a taiga-config.env y rellena los valores" >&2
  exit 1
fi

echo "Autenticando contra Taiga (${TAIGA_API_URL}/auth)..."

RESPONSE=$(curl -s -X POST "${TAIGA_API_URL}/auth" \
  -H "Content-Type: application/json" \
  -d "{\"username\":\"${TAIGA_USERNAME}\",\"password\":\"${TAIGA_PASSWORD}\",\"type\":\"${TAIGA_AUTH_TYPE}\"}")

# Extraer el auth_token
AUTH_TOKEN=$(echo "${RESPONSE}" | python3 -c "
import sys, json
try:
    data = json.load(sys.stdin)
    print(data.get('auth_token', ''))
except Exception:
    print('')
")

if [[ -z "${AUTH_TOKEN}" ]]; then
  echo "ERROR: No se pudo obtener el auth_token." >&2
  echo "  Respuesta: ${RESPONSE}" >&2
  exit 1
fi

# Guardar el token
echo "${AUTH_TOKEN}" > "${TAIGA_TOKEN_FILE}"
chmod 600 "${TAIGA_TOKEN_FILE}"

echo "Autenticación exitosa. Token guardado en ${TAIGA_TOKEN_FILE}"
echo "${AUTH_TOKEN}"