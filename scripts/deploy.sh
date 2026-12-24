#!/usr/bin/env bash
# US-8.2: tao hoac cap nhat stack cha (main.yaml) o 1 region.
# Cach dung: scripts/deploy.sh <us-east-1|us-west-2> [dev|prod]
#   - Doc parameters/<env>-<region>.json (KHONG chua password va TemplateBucket)
#   - Password DB: lay tu bien moi truong DB_PASSWORD, neu khong co thi hoi luc chay
#   - Gan tag Project + Owner, cho den khi CREATE/UPDATE_COMPLETE
set -euo pipefail

PROJECT="${PROJECT:-nested-stacks}"
REGION="${1:-}"
ENVIRONMENT="${2:-dev}"

if [[ "$REGION" != "us-east-1" && "$REGION" != "us-west-2" ]]; then
  echo "Dung: $0 <us-east-1|us-west-2> [dev|prod]" >&2
  exit 1
fi
if [[ "$ENVIRONMENT" != "dev" && "$ENVIRONMENT" != "prod" ]]; then
  echo "Environment phai la dev hoac prod" >&2
  exit 1
fi

PARAM_FILE="parameters/${ENVIRONMENT}-${REGION}.json"
STACK_NAME="${PROJECT}-${ENVIRONMENT}"
MERGED="parameters/.merged.local.json"   # khop *.local.json trong .gitignore

[[ -f "$PARAM_FILE" ]] || { echo "Khong thay $PARAM_FILE" >&2; exit 1; }

# Tim python (can de ghep password vao file parameters bang JSON an toan)
PY=""
for c in python3 python; do
  if "$c" -c 'import sys' >/dev/null 2>&1; then PY="$c"; break; fi
done
[[ -n "$PY" ]] || { echo "Khong tim thay python. Kich hoat venv truoc khi chay." >&2; exit 1; }

# Windows (aws.exe) in ra CRLF, nen bo ky tu \r
aws_text() { aws "$@" --output text | tr -d '\r'; }

ACCOUNT_ID="$(aws_text sts get-caller-identity --query Account)"
BUCKET="${PROJECT}-cfn-templates-${ACCOUNT_ID}-${REGION}"
TEMPLATE_URL="https://${BUCKET}.s3.${REGION}.amazonaws.com/main.yaml"

echo "==> Account: ${ACCOUNT_ID} | Region: ${REGION} | Stack: ${STACK_NAME}"

# Template phai duoc upload truoc (US-8.1)
if ! aws s3api head-object --bucket "$BUCKET" --key main.yaml --region "$REGION" >/dev/null 2>&1; then
  echo "Khong thay s3://${BUCKET}/main.yaml. Chay scripts/upload-templates.sh ${REGION} truoc." >&2
  exit 1
fi

# Password: bien moi truong hoac nhap tay (khong hien ra man hinh, khong luu vao Git)
if [[ -z "${DB_PASSWORD:-}" ]]; then
  read -r -s -p "Nhap DBPassword (>= 8 ky tu): " DB_PASSWORD
  echo
fi
if [[ ${#DB_PASSWORD} -lt 8 ]]; then
  echo "DBPassword phai co it nhat 8 ky tu" >&2
  exit 1
fi
export DB_PASSWORD TEMPLATE_BUCKET="$BUCKET"

# Ghep TemplateBucket + DBPassword vao file parameters tam; xoa khi script ket thuc
trap 'rm -f "$MERGED"' EXIT
OWNER="$("$PY" - "$PARAM_FILE" "$MERGED" <<'PYEOF' | tr -d '\r'
import json, os, sys
src, dst = sys.argv[1], sys.argv[2]
with open(src, encoding="utf-8-sig") as f:
    params = json.load(f)
keys = {p["ParameterKey"] for p in params}
for k, v in (("TemplateBucket", os.environ["TEMPLATE_BUCKET"]),
             ("DBPassword", os.environ["DB_PASSWORD"])):
    if k in keys:
        sys.exit("File parameters khong duoc chua " + k + " (script tu them)")
    params.append({"ParameterKey": k, "ParameterValue": v})
with open(dst, "w", encoding="utf-8") as f:
    json.dump(params, f)
print(next((p["ParameterValue"] for p in params if p["ParameterKey"] == "Owner"), "unknown"))
PYEOF
)"

if grep -q '"0.0.0.0/0"' "$PARAM_FILE"; then
  echo "CANH BAO: SshAllowedCidr dang la 0.0.0.0/0. Doi thanh <IP-cua-ban>/32 khi demo (US-5.4)." >&2
fi

STATUS="$(aws_text cloudformation describe-stacks --stack-name "$STACK_NAME" --region "$REGION" \
  --query 'Stacks[0].StackStatus' 2>/dev/null || true)"

TAGS=("Key=Project,Value=${PROJECT}" "Key=Owner,Value=${OWNER}" "Key=Environment,Value=${ENVIRONMENT}")

case "$STATUS" in
  "")
    ACTION="create"
    echo "==> Tao stack moi..."
    aws cloudformation create-stack --stack-name "$STACK_NAME" --region "$REGION" \
      --template-url "$TEMPLATE_URL" --parameters "file://${MERGED}" --tags "${TAGS[@]}" >/dev/null
    WAITER="stack-create-complete"
    ;;
  CREATE_COMPLETE|UPDATE_COMPLETE|UPDATE_ROLLBACK_COMPLETE)
    ACTION="update"
    echo "==> Stack da co (${STATUS}), cap nhat..."
    if ! OUT="$(aws cloudformation update-stack --stack-name "$STACK_NAME" --region "$REGION" \
        --template-url "$TEMPLATE_URL" --parameters "file://${MERGED}" --tags "${TAGS[@]}" 2>&1)"; then
      if grep -q "No updates are to be performed" <<<"$OUT"; then
        echo "==> Khong co thay doi nao de cap nhat."
        exit 0
      fi
      echo "$OUT" >&2
      exit 1
    fi
    WAITER="stack-update-complete"
    ;;
  *)
    echo "Stack dang o trang thai ${STATUS}. Chay scripts/delete.sh ${REGION} ${ENVIRONMENT} roi deploy lai." >&2
    exit 1
    ;;
esac

echo "==> Cho ${WAITER} (RDS mat khoang 10-15 phut)..."
if ! aws cloudformation wait "$WAITER" --stack-name "$STACK_NAME" --region "$REGION"; then
  echo "THAT BAI. Cac su kien loi:" >&2
  aws cloudformation describe-stack-events --stack-name "$STACK_NAME" --region "$REGION" \
    --query "StackEvents[?contains(ResourceStatus,'FAILED')].[LogicalResourceId,ResourceStatusReason]" \
    --output text | tr -d '\r' | head -n 10 >&2 || true
  exit 1
fi

echo "==> Xong (${ACTION}). Outputs:"
aws cloudformation describe-stacks --stack-name "$STACK_NAME" --region "$REGION" \
  --query 'Stacks[0].Outputs[].[OutputKey,OutputValue]' --output table
