#!/usr/bin/env bash
# US-8.1: lint template roi dong bo len S3 bucket cua tung region.
# Cach dung: scripts/upload-templates.sh [us-east-1|us-west-2]   (khong tham so = ca 2 region)
set -euo pipefail

PROJECT="${PROJECT:-nested-stacks}"
ALL_REGIONS=(us-east-1 us-west-2)

# --- 1. Co tham so thi dung tham so, khong thi chay ca 2 region ---
if [ $# -ge 1 ]; then
  case "$1" in
    us-east-1|us-west-2) REGIONS=("$1") ;;
    *) echo "Region khong hop le: $1 (chi nhan us-east-1 hoac us-west-2)" >&2; exit 1 ;;
  esac
else
  REGIONS=("${ALL_REGIONS[@]}")
fi

# --- 2. Kiem tra thu muc template ---
if [ ! -d templates ]; then
  echo "Khong thay thu muc templates. Chay script tu thu muc goc cua repo." >&2
  exit 1
fi

# --- 3. cfn-lint truoc; loi thi dung, khong upload (bo qua warning) ---
echo "==> Chay cfn-lint..."
if command -v uv >/dev/null 2>&1; then
  LINT=(uv run cfn-lint)
elif command -v cfn-lint >/dev/null 2>&1; then
  LINT=(cfn-lint)
else
  echo "Khong tim thay uv hoac cfn-lint." >&2
  exit 1
fi
"${LINT[@]}" --ignore-checks W -- templates/*.yaml

# --- 4. Upload len bucket tung region ---
ACCOUNT_ID="$(aws sts get-caller-identity --query Account --output text | tr -d '\r')"
for REGION in "${REGIONS[@]}"; do
  BUCKET="${PROJECT}-cfn-templates-${ACCOUNT_ID}-${REGION}"
  echo "==> [${REGION}] Account ${ACCOUNT_ID} -> s3://${BUCKET}/"
  if ! aws s3api head-bucket --bucket "$BUCKET" --region "$REGION" >/dev/null 2>&1; then
    echo "Bucket ${BUCKET} chua ton tai o ${REGION}. Tao bucket truoc (US-0.3)." >&2
    exit 1
  fi
  aws s3 sync templates/ "s3://${BUCKET}/" --region "$REGION" --exclude "*" --include "*.yaml"
done
echo "==> Upload xong."
