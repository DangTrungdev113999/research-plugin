#!/usr/bin/env bash
# ============================================================
# Arkon ingest — đẩy MỘT file (dossier hoặc nguồn raw) vào Arkon KB.
# Verbatim-aware: primary-legal -> preserve_verbatim=true (bỏ qua LLM/MRP).
# REST API: http://localhost:5055 (đã xác minh; KHÔNG phải 8000).
# Idempotent ở tầng gọi: orchestrator skip nếu manifest đã có arkon_source_id.
#
# Usage:
#   arkon_ingest.sh <file> <title> <aspect> <tag>
#     <file>   : đường dẫn file (.md/.pdf/.docx...)
#     <title>  : tiêu đề hiển thị
#     <aspect> : luat | chinh-sach | chi-so | an-le   (-> KnowledgeType)
#     <tag>    : primary-legal | secondary            (-> preserve_verbatim)
#
# Env (đọc từ arkon/.env.docker nếu có): DEFAULT_ADMIN_EMAIL/PASSWORD
# ============================================================
set -euo pipefail

ARKON_URL="${ARKON_URL:-http://localhost:5055}"
ARKON_ENV="${ARKON_ENV:-$HOME/Desktop/arkon/.env.docker}"
DEPT_NAME="Sở hữu trí tuệ"

FILE="${1:?Thiếu <file>}"
TITLE="${2:?Thiếu <title>}"
ASPECT="${3:?Thiếu <aspect>}"
TAG="${4:?Thiếu <tag>}"

[[ -f "$FILE" ]] || { echo "ERR: không thấy file $FILE" >&2; exit 1; }

# preserve_verbatim theo tag
if [[ "$TAG" == "primary-legal" ]]; then VERBATIM=true; else VERBATIM=false; fi

# KnowledgeType slug + tên theo aspect
case "$ASPECT" in
  luat)        KT_SLUG="luat-shtt";  KT_NAME="Luật SHTT" ;;
  chinh-sach)  KT_SLUG="chinh-sach"; KT_NAME="Chính sách" ;;
  chi-so)      KT_SLUG="chi-so";     KT_NAME="Chỉ số" ;;
  an-le)       KT_SLUG="an-le";      KT_NAME="Án lệ" ;;
  *) echo "ERR: aspect không hợp lệ: $ASPECT" >&2; exit 1 ;;
esac

# Credentials
ADMIN_EMAIL="${DEFAULT_ADMIN_EMAIL:-admin@arkon.local}"
ADMIN_PASSWORD="${DEFAULT_ADMIN_PASSWORD:-}"
if [[ -f "$ARKON_ENV" ]]; then
  set -a; # shellcheck disable=SC1090
  source "$ARKON_ENV"; set +a
  ADMIN_EMAIL="${DEFAULT_ADMIN_EMAIL:-$ADMIN_EMAIL}"
  ADMIN_PASSWORD="${DEFAULT_ADMIN_PASSWORD:-$ADMIN_PASSWORD}"
fi
[[ -n "$ADMIN_PASSWORD" ]] || { echo "ERR: thiếu DEFAULT_ADMIN_PASSWORD (set env hoặc $ARKON_ENV)" >&2; exit 1; }

req() { curl -sS --fail-with-body "$@"; }

# 0) Health gate
HEALTH=$(req "$ARKON_URL/health" || true)
echo "$HEALTH" | grep -q '"status":"healthy"' || { echo "ERR: Arkon không healthy: $HEALTH" >&2; exit 2; }

# 1) Login -> JWT
TOKEN=$(req -X POST "$ARKON_URL/api/auth/login" \
  -H "Content-Type: application/json" \
  -d "{\"email\":\"$ADMIN_EMAIL\",\"password\":\"$ADMIN_PASSWORD\"}" \
  | python3 -c 'import sys,json;print(json.load(sys.stdin)["access_token"])')
AUTH=(-H "Authorization: Bearer $TOKEN")

# 2) Đảm bảo Department (idempotent)
DEPT_ID=$(req "${AUTH[@]}" "$ARKON_URL/api/departments" \
  | python3 -c "import sys,json;d=[x for x in json.load(sys.stdin) if x.get('name')=='$DEPT_NAME'];print(d[0]['id'] if d else '')")
if [[ -z "$DEPT_ID" ]]; then
  DEPT_ID=$(req "${AUTH[@]}" -X POST "$ARKON_URL/api/departments" \
    -H "Content-Type: application/json" \
    -d "{\"name\":\"$DEPT_NAME\",\"description\":\"Nghiên cứu sở hữu trí tuệ\"}" \
    | python3 -c 'import sys,json;print(json.load(sys.stdin)["id"])')
fi

# 3) Đảm bảo KnowledgeType (idempotent)
KT_ID=$(req "$ARKON_URL/api/knowledge-types" \
  | python3 -c "import sys,json;d=[x for x in json.load(sys.stdin) if x.get('slug')=='$KT_SLUG'];print(d[0]['id'] if d else '')")
if [[ -z "$KT_ID" ]]; then
  KT_ID=$(req "${AUTH[@]}" -X POST "$ARKON_URL/api/knowledge-types" \
    -H "Content-Type: application/json" \
    -d "{\"name\":\"$KT_NAME\",\"slug\":\"$KT_SLUG\",\"color\":\"#6366f1\",\"description\":\"SHTT - $KT_NAME\"}" \
    | python3 -c 'import sys,json;print(json.load(sys.stdin)["id"])')
fi

# 4) Upload
echo "→ Upload: $TITLE  [aspect=$ASPECT tag=$TAG verbatim=$VERBATIM]"
SRC=$(req "${AUTH[@]}" -X POST "$ARKON_URL/api/sources/upload" \
  -F "file=@$FILE" \
  -F "title=$TITLE" \
  -F "knowledge_type_id=$KT_ID" \
  -F "department_ids=$DEPT_ID" \
  -F "preserve_verbatim=$VERBATIM")
SOURCE_ID=$(echo "$SRC" | python3 -c 'import sys,json;print(json.load(sys.stdin)["id"])')
echo "  source_id=$SOURCE_ID"

# 5) Poll tới ready (auto-approve plan nếu kẹt plan_ready)
for i in $(seq 1 120); do
  P=$(req "${AUTH[@]}" "$ARKON_URL/api/sources/$SOURCE_ID/progress")
  ST=$(echo "$P" | python3 -c 'import sys,json;print(json.load(sys.stdin).get("status",""))')
  PCT=$(echo "$P" | python3 -c 'import sys,json;print(json.load(sys.stdin).get("progress",""))')
  echo "  [$ST] $PCT%"
  case "$ST" in
    ready) echo "✅ ready: $SOURCE_ID"; echo "ARKON_SOURCE_ID=$SOURCE_ID"; exit 0 ;;
    error) echo "ERR: ingest lỗi (source $SOURCE_ID)" >&2; exit 3 ;;
    plan_ready)
      # MRP_AUTO_APPROVE_PLAN tắt -> approve thủ công
      req "${AUTH[@]}" -X POST "$ARKON_URL/api/sources/$SOURCE_ID/plan/approve" \
        -H "Content-Type: application/json" -d '{"note":"auto-approve by research pipeline"}' >/dev/null || true ;;
    awaiting_approval)
      req "${AUTH[@]}" -X POST "$ARKON_URL/api/sources/$SOURCE_ID/approve-extraction" \
        -H "Content-Type: application/json" -d '{}' >/dev/null || true ;;
  esac
  sleep 5
done
echo "ERR: timeout chờ ready (source $SOURCE_ID)" >&2; exit 4
