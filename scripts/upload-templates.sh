#!/usr/bin/env bash
# US-8.1: Upload template len S3 bucket cua tung region.
#
# Cach dung (chay tu thu muc goc cua repo):
#   ./scripts/upload-templates.sh                # upload ca us-east-1 va us-west-2
#   ./scripts/upload-templates.sh us-east-1      # chi upload 1 region
#   PROJECT=nested-stacks ./scripts/upload-templates.sh
#
# Ten bucket theo quy uoc US-0.3: <project>-cfn-templates-<accountid>-<region>

set -euo pipefail   # loi o bat ky lenh nao la dung script, bien chua khai bao cung la loi

PROJECT="${PROJECT:-nested-stacks}"        # co the ghi de bang bien moi truong
TEMPLATE_DIR="templates"
ALL_REGIONS=("us-east-1" "us-west-2")

# --- 1. Chon region: co tham so thi dung tham so, khong thi chay ca 2 ---
if [ $# -ge 1 ]; then
  case "$1" in
    us-east-1|us-west-2) REGIONS=("$1") ;;
    *) echo "Region khong hop le: $1 (chi nhan us-east-1 hoac us-west-2)" >&2; exit 1 ;;
  esac
else
  REGIONS=("${ALL_REGIONS[@]}")
fi

# --- 2. Kiem tra thu muc template ---
if [ ! -d "$TEMPLATE_DIR" ]; then
  echo "Khong thay thu muc $TEMPLATE_DIR. Hay chay script tu thu muc goc cua repo." >&2
  exit 1
fi

# --- 3. Chay cfn-lint truoc, co loi thi dung, khong upload ---
echo "==> Chay cfn-lint..."
# Uu tien cfn-lint trong .venv cua project (khong phu thuoc PATH), sau do moi toi uv / cfn-lint
if [ -x ".venv/Scripts/cfn-lint.exe" ]; then
  LINT=(.venv/Scripts/cfn-lint.exe)
elif [ -x ".venv/bin/cfn-lint" ]; then
  LINT=(.venv/bin/cfn-lint)
elif command -v uv >/dev/null 2>&1; then
  LINT=(uv run cfn-lint)
elif command -v cfn-lint >/dev/null 2>&1; then
  LINT=(cfn-lint)
else
  echo "Khong tim thay cfn-lint. Chay 'uv sync' trong thu muc project de tao .venv." >&2
  exit 1
fi
# Dau -- tach tuy chon khoi danh sach file (neu khong -i se nuot luon cac file phia sau)
# --non-zero-exit-code error: chi loi (E) moi lam script dung, warning (W) thi bo qua
"${LINT[@]}" --non-zero-exit-code error -i W -- "$TEMPLATE_DIR"/*.yaml
echo "cfn-lint OK"

# Tim lenh aws (Git Bash tren Windows co the can aws.exe)
if command -v aws >/dev/null 2>&1; then
  AWS=aws
elif command -v aws.exe >/dev/null 2>&1; then
  AWS=aws.exe
else
  echo "Khong tim thay aws CLI trong bash nay. Hay chay bang Git Bash." >&2
  exit 1
fi

# --- 4. Lay Account ID de ghep ten bucket (cung la buoc kiem tra credentials con han) ---
# tr -d: aws.exe tren Windows tra ve ky tu xuong dong CR o cuoi, can bo di
ACCOUNT_ID="$("$AWS" sts get-caller-identity --query Account --output text | tr -d '\r\n')"

# --- 5. Upload tung region ---
for REGION in "${REGIONS[@]}"; do
  BUCKET="${PROJECT}-cfn-templates-${ACCOUNT_ID}-${REGION}"
  echo "==> Region $REGION, bucket $BUCKET"

  # Bucket tao ngoai stack (US-0.3), neu chua co thi bao loi ro rang
  if ! "$AWS" s3api head-bucket --bucket "$BUCKET" --region "$REGION" 2>/dev/null; then
    echo "Khong thay bucket $BUCKET. Kiem tra lai ten (PROJECT=$PROJECT) hoac tao bucket truoc." >&2
    exit 1
  fi

  # Chi dong bo file .yaml; khong dung --delete de tranh xoa nham file tren bucket
  "$AWS" s3 sync "$TEMPLATE_DIR/" "s3://${BUCKET}/" \
    --region "$REGION" \
    --exclude "*" --include "*.yaml"
done

echo "==> Upload xong."
