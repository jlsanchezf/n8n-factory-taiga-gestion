#!/usr/bin/env bash
# =============================================================================
# test-taiga-suite.sh - Suite de tests para validar los scripts de gestión Taiga
# Valida: autenticación, proyectos, tareas, user stories, epics, issues,
#         usuarios, webhooks, tags, prioridades, severidades y n8n
# =============================================================================

set -uo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_FILE="${SCRIPT_DIR}/taiga-config.env"

if [[ -f "${CONFIG_FILE}" ]]; then
  # shellcheck disable=SC1090
  source "${CONFIG_FILE}"
fi

TAIGA_API_URL="${TAIGA_API_URL:-http://127.0.0.1:4021/api/v1}"
TAIGA_USERNAME="${TAIGA_USERNAME:-admin@admin.com}"
TAIGA_PASSWORD="${TAIGA_PASSWORD:-Admin123456!}"
TAIGA_PROJECT_ID="${TAIGA_PROJECT_ID:-1}"
TAIGA_TOKEN_FILE="${TAIGA_TOKEN_FILE:-/tmp/taiga-token-test.txt}"

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

TESTS_PASSED=0
TESTS_FAILED=0
TESTS_SKIPPED=0
TESTS_TOTAL=0

pass() { echo -e "${GREEN}[PASS]${NC} $1"; TESTS_PASSED=$((TESTS_PASSED + 1)); TESTS_TOTAL=$((TESTS_TOTAL + 1)); }
fail() { echo -e "${RED}[FAIL]${NC} $1"; TESTS_FAILED=$((TESTS_FAILED + 1)); TESTS_TOTAL=$((TESTS_TOTAL + 1)); }
skip() { echo -e "${YELLOW}[SKIP]${NC} $1"; TESTS_SKIPPED=$((TESTS_SKIPPED + 1)); TESTS_TOTAL=$((TESTS_TOTAL + 1)); }
info() { echo -e "      $1"; }

get_token() {
  if [[ -f "${TAIGA_TOKEN_FILE}" ]]; then
    cat "${TAIGA_TOKEN_FILE}"
  else
    echo ""
  fi
}

api_call() {
  local method="$1"
  local endpoint="$2"
  local data="${3:-}"
  local token
  token="$(get_token)"

  if [[ -z "${token}" ]]; then
    echo "{\"error\":\"no_token\"}"
    return 1
  fi

  local curl_args=(-s -X "${method}" "${TAIGA_API_URL}${endpoint}"
    -H "Authorization: Bearer ${token}"
    -H "Content-Type: application/json")
  if [[ -n "${data}" ]]; then
    curl_args+=(-d "${data}")
  fi
  curl "${curl_args[@]}" 2>/dev/null
}

extract_field() {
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

extract_id() {
  echo "$1" | python3 -c "
import sys, json
try:
    data = json.load(sys.stdin)
    print(data.get('id', ''))
except Exception:
    print('')
" 2>/dev/null
}

extract_count() {
  echo "$1" | python3 -c "
import sys, json
try:
    data = json.load(sys.stdin)
    print(len(data) if isinstance(data, list) else 0)
except Exception:
    print('0')
" 2>/dev/null
}

# =============================================================================
# TEST 1: Servicios disponibles
# =============================================================================
test_services() {
  echo ""
  echo "============================================================"
  echo "TEST 1: Servicios disponibles"
  echo "============================================================"

  local code
  code=$(curl -s -o /dev/null -w "%{http_code}" "${TAIGA_API_URL}/" 2>/dev/null || echo "000")
  if [[ "${code}" == "200" || "${code}" == "404" ]]; then
    pass "Taiga API responde (HTTP ${code})"
  else
    fail "Taiga API no responde (HTTP ${code})"
  fi

  code=$(curl -s -o /dev/null -w "%{http_code}" "http://127.0.0.1:5678/" 2>/dev/null || echo "000")
  if [[ "${code}" == "200" ]]; then
    pass "n8n responde (HTTP ${code})"
  else
    fail "n8n no responde (HTTP ${code})"
  fi

  code=$(curl -s -o /dev/null -w "%{http_code}" "http://127.0.0.1:3000/" 2>/dev/null || echo "000")
  if [[ "${code}" == "200" ]]; then
    pass "Wiki.js responde (HTTP ${code})"
  else
    fail "Wiki.js no responde (HTTP ${code})"
  fi
}

# =============================================================================
# TEST 2: Autenticación
# =============================================================================
test_auth() {
  echo ""
  echo "============================================================"
  echo "TEST 2: Autenticación contra Taiga API"
  echo "============================================================"

  local response
  response=$(curl -s -X POST "${TAIGA_API_URL}/auth" \
    -H "Content-Type: application/json" \
    -d "{\"username\":\"${TAIGA_USERNAME}\",\"password\":\"${TAIGA_PASSWORD}\",\"type\":\"normal\"}" 2>/dev/null)

  local auth_token
  auth_token=$(echo "${response}" | python3 -c "
import sys, json
try:
    data = json.load(sys.stdin)
    print(data.get('auth_token', ''))
except Exception:
    print('')
" 2>/dev/null)

  if [[ -n "${auth_token}" ]]; then
    pass "Autenticación exitosa"
    echo "${auth_token}" > "${TAIGA_TOKEN_FILE}"
    chmod 600 "${TAIGA_TOKEN_FILE}"
  else
    fail "Autenticación fallida"
    info "Respuesta: ${response:0:200}"
  fi
}

# =============================================================================
# TEST 3: Proyectos
# =============================================================================
test_projects() {
  echo ""
  echo "============================================================"
  echo "TEST 3: Proyectos"
  echo "============================================================"

  local token
  token="$(get_token)"
  if [[ -z "${token}" ]]; then
    skip "Sin token - saltando TEST 3"
    return
  fi

  local response
  response=$(api_call "GET" "/projects")

  local error_msg
  error_msg=$(extract_field "${response}" "detail")
  if [[ -z "${error_msg}" ]]; then
    local count
    count=$(extract_count "${response}")
    pass "Proyectos listados: ${count}"
  else
    fail "Error listando proyectos: ${error_msg}"
  fi
}

# =============================================================================
# TEST 4: Tareas (CRUD completo)
# =============================================================================
test_tasks() {
  echo ""
  echo "============================================================"
  echo "TEST 4: Tareas (CRUD completo)"
  echo "============================================================"

  local token
  token="$(get_token)"
  if [[ -z "${token}" ]]; then
    skip "Sin token - saltando TEST 4"
    return
  fi

  # Crear tarea
  local payload
  payload=$(python3 -c "
import json
print(json.dumps({'subject': 'Test tarea suite', 'project': ${TAIGA_PROJECT_ID}, 'description': 'Tarea de prueba'}))
")
  local response
  response=$(api_call "POST" "/tasks" "${payload}")
  local task_id
  task_id=$(extract_id "${response}")

  if [[ -n "${task_id}" ]]; then
    pass "Tarea creada (ID: ${task_id})"

    # Obtener
    response=$(api_call "GET" "/tasks/${task_id}")
    local err
    err=$(extract_field "${response}" "detail")
    if [[ -z "${err}" ]]; then
      pass "Tarea obtenida (ID: ${task_id})"
    else
      fail "Error obteniendo tarea: ${err}"
    fi

    # Actualizar
    response=$(api_call "PATCH" "/tasks/${task_id}" '{"subject":"Test tarea suite actualizada"}')
    err=$(extract_field "${response}" "detail")
    if [[ -z "${err}" ]]; then
      pass "Tarea actualizada (ID: ${task_id})"
    else
      fail "Error actualizando tarea: ${err}"
    fi

    # Comentario
    response=$(api_call "POST" "/tasks/${task_id}/comments" '{"text":"Comentario de prueba"}')
    err=$(extract_field "${response}" "detail")
    if [[ -z "${err}" ]]; then
      pass "Comentario añadido a tarea ${task_id}"
    else
      fail "Error añadiendo comentario: ${err}"
    fi

    # Eliminar
    response=$(api_call "DELETE" "/tasks/${task_id}")
    err=$(extract_field "${response}" "detail")
    if [[ -z "${err}" ]]; then
      pass "Tarea eliminada (ID: ${task_id})"
    else
      fail "Error eliminando tarea: ${err}"
    fi
  else
    fail "Error creando tarea"
    info "Respuesta: ${response:0:200}"
  fi
}

# =============================================================================
# TEST 5: User Stories
# =============================================================================
test_user_stories() {
  echo ""
  echo "============================================================"
  echo "TEST 5: User Stories"
  echo "============================================================"

  local token
  token="$(get_token)"
  if [[ -z "${token}" ]]; then
    skip "Sin token - saltando TEST 5"
    return
  fi

  local payload
  payload=$(python3 -c "
import json
print(json.dumps({'subject': 'Test US', 'project': ${TAIGA_PROJECT_ID}, 'description': 'US de prueba'}))
")
  local response
  response=$(api_call "POST" "/user-stories" "${payload}")
  local us_id
  us_id=$(extract_id "${response}")

  if [[ -n "${us_id}" ]]; then
    pass "US creada (ID: ${us_id})"
    response=$(api_call "DELETE" "/user-stories/${us_id}")
    local err
    err=$(extract_field "${response}" "detail")
    if [[ -z "${err}" ]]; then
      pass "US eliminada (ID: ${us_id})"
    else
      fail "Error eliminando US: ${err}"
    fi
  else
    fail "Error creando US"
    info "Respuesta: ${response:0:200}"
  fi
}

# =============================================================================
# TEST 6: Epics
# =============================================================================
test_epics() {
  echo ""
  echo "============================================================"
  echo "TEST 6: Epics"
  echo "============================================================"

  local token
  token="$(get_token)"
  if [[ -z "${token}" ]]; then
    skip "Sin token - saltando TEST 6"
    return
  fi

  local payload
  payload=$(python3 -c "
import json
print(json.dumps({'name': 'Test Epic', 'project': ${TAIGA_PROJECT_ID}}))
")
  local response
  response=$(api_call "POST" "/epics" "${payload}")
  local epic_id
  epic_id=$(extract_id "${response}")

  if [[ -n "${epic_id}" ]]; then
    pass "Epic creado (ID: ${epic_id})"
    response=$(api_call "DELETE" "/epics/${epic_id}")
    local err
    err=$(extract_field "${response}" "detail")
    if [[ -z "${err}" ]]; then
      pass "Epic eliminado (ID: ${epic_id})"
    else
      fail "Error eliminando Epic: ${err}"
    fi
  else
    fail "Error creando Epic"
    info "Respuesta: ${response:0:200}"
  fi
}

# =============================================================================
# TEST 7: Issues
# =============================================================================
test_issues() {
  echo ""
  echo "============================================================"
  echo "TEST 7: Issues"
  echo "============================================================"

  local token
  token="$(get_token)"
  if [[ -z "${token}" ]]; then
    skip "Sin token - saltando TEST 7"
    return
  fi

  local payload
  payload=$(python3 -c "
import json
print(json.dumps({'subject': 'Test Issue', 'project': ${TAIGA_PROJECT_ID}, 'description': 'Issue de prueba'}))
")
  local response
  response=$(api_call "POST" "/issues" "${payload}")
  local issue_id
  issue_id=$(extract_id "${response}")

  if [[ -n "${issue_id}" ]]; then
    pass "Issue creado (ID: ${issue_id})"
    response=$(api_call "DELETE" "/issues/${issue_id}")
    local err
    err=$(extract_field "${response}" "detail")
    if [[ -z "${err}" ]]; then
      pass "Issue eliminado (ID: ${issue_id})"
    else
      fail "Error eliminando Issue: ${err}"
    fi
  else
    fail "Error creando Issue"
    info "Respuesta: ${response:0:200}"
  fi
}

# =============================================================================
# TEST 8: Usuarios
# =============================================================================
test_users() {
  echo ""
  echo "============================================================"
  echo "TEST 8: Usuarios"
  echo "============================================================"

  local token
  token="$(get_token)"
  if [[ -z "${token}" ]]; then
    skip "Sin token - saltando TEST 8"
    return
  fi

  local response
  response=$(api_call "GET" "/users")

  local error_msg
  error_msg=$(extract_field "${response}" "detail")
  if [[ -z "${error_msg}" ]]; then
    local count
    count=$(extract_count "${response}")
    pass "Usuarios listados: ${count}"
  else
    fail "Error listando usuarios: ${error_msg}"
  fi
}

# =============================================================================
# TEST 9: Webhooks
# =============================================================================
test_webhooks() {
  echo ""
  echo "============================================================"
  echo "TEST 9: Webhooks"
  echo "============================================================"

  local token
  token="$(get_token)"
  if [[ -z "${token}" ]]; then
    skip "Sin token - saltando TEST 9"
    return
  fi

  local response
  response=$(api_call "GET" "/webhooks?project=${TAIGA_PROJECT_ID}")

  local error_msg
  error_msg=$(extract_field "${response}" "detail")
  if [[ -z "${error_msg}" ]]; then
    local count
    count=$(extract_count "${response}")
    pass "Webhooks listados: ${count}"
  else
    fail "Error listando webhooks: ${error_msg}"
  fi
}

# =============================================================================
# TEST 10: Tags
# =============================================================================
test_tags() {
  echo ""
  echo "============================================================"
  echo "TEST 10: Tags"
  echo "============================================================"

  local token
  token="$(get_token)"
  if [[ -z "${token}" ]]; then
    skip "Sin token - saltando TEST 10"
    return
  fi

  local response
  response=$(api_call "GET" "/tags?project=${TAIGA_PROJECT_ID}")

  local error_msg
  error_msg=$(extract_field "${response}" "detail")
  if [[ -z "${error_msg}" ]]; then
    local count
    count=$(extract_count "${response}")
    pass "Tags listados: ${count}"
  else
    fail "Error listando tags: ${error_msg}"
  fi
}

# =============================================================================
# TEST 11: Prioridades
# =============================================================================
test_priorities() {
  echo ""
  echo "============================================================"
  echo "TEST 11: Prioridades"
  echo "============================================================"

  local token
  token="$(get_token)"
  if [[ -z "${token}" ]]; then
    skip "Sin token - saltando TEST 11"
    return
  fi

  local response
  response=$(api_call "GET" "/priorities?project=${TAIGA_PROJECT_ID}")

  local error_msg
  error_msg=$(extract_field "${response}" "detail")
  if [[ -z "${error_msg}" ]]; then
    local count
    count=$(extract_count "${response}")
    pass "Prioridades listadas: ${count}"
  else
    fail "Error listando prioridades: ${error_msg}"
  fi
}

# =============================================================================
# TEST 12: Severidades
# =============================================================================
test_severities() {
  echo ""
  echo "============================================================"
  echo "TEST 12: Severidades"
  echo "============================================================"

  local token
  token="$(get_token)"
  if [[ -z "${token}" ]]; then
    skip "Sin token - saltando TEST 12"
    return
  fi

  local response
  response=$(api_call "GET" "/severities?project=${TAIGA_PROJECT_ID}")

  local error_msg
  error_msg=$(extract_field "${response}" "detail")
  if [[ -z "${error_msg}" ]]; then
    local count
    count=$(extract_count "${response}")
    pass "Severidades listadas: ${count}"
  else
    fail "Error listando severidades: ${error_msg}"
  fi
}

# =============================================================================
# TEST 13: Webhook n8n
# =============================================================================
test_n8n_webhook() {
  echo ""
  echo "============================================================"
  echo "TEST 13: Webhook n8n (taiga-telegram)"
  echo "============================================================"

  local response
  response=$(curl -s -X POST "http://127.0.0.1:5678/webhook/taiga-telegram" \
    -H "Content-Type: application/json" \
    -d '{"event_type":"test","project":"Prueba","user":"test","entity_type":"task","entity_id":"0","entity_subject":"Test de webhook"}' 2>/dev/null)

  if echo "${response}" | grep -q '"ok":true'; then
    pass "Webhook n8n responde correctamente"
  elif echo "${response}" | grep -q '"ok":false'; then
    fail "Webhook n8n respondió con error (ok:false)"
    info "Respuesta: ${response:0:200}"
  elif echo "${response}" | grep -q "404"; then
    fail "Webhook de n8n no registrado (404)"
  else
    fail "Webhook de n8n respondió inesperadamente"
    info "Respuesta: ${response:0:200}"
  fi
}

# =============================================================================
# Ejecutar todos los tests
# =============================================================================

echo ""
echo "============================================================"
echo "  Suite de Tests - Gestión de Taiga"
echo "============================================================"
echo "API URL: ${TAIGA_API_URL}"
echo "Proyecto: ${TAIGA_PROJECT_ID}"
echo "Fecha: $(date)"
echo "============================================================"

test_services
test_auth
test_projects
test_tasks
test_user_stories
test_epics
test_issues
test_users
test_webhooks
test_tags
test_priorities
test_severities
test_n8n_webhook

# =============================================================================
# Resumen
# =============================================================================

echo ""
echo "============================================================"
echo "  RESUMEN DE TESTS"
echo "============================================================"
echo -e "${GREEN}Aprobados: ${TESTS_PASSED}${NC}"
echo -e "${RED}Fallidos: ${TESTS_FAILED}${NC}"
echo -e "${YELLOW}Omitidos: ${TESTS_SKIPPED}${NC}"
echo -e "${BLUE}Total:     ${TESTS_TOTAL}${NC}"
echo ""

if [[ ${TESTS_FAILED} -gt 0 ]]; then
  echo -e "${RED}⚠️  Algunos tests fallaron. Revisar los errores arriba.${NC}"
  exit 1
else
  echo -e "${GREEN}✅ Todos los tests pasaron exitosamente.${NC}"
  exit 0
fi