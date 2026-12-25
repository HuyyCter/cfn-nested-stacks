#!/usr/bin/env bash
# US-8.2: xoa stack cha (keo theo cac stack con) o 1 region va cho DELETE_COMPLETE.
# Cach dung: scripts/delete.sh <us-east-1|us-west-2> [dev|prod] [-y]
set -euo pipefail

PROJECT="${PROJECT:-nested-stacks}"
REGION="${1:-}"
ENVIRONMENT="${2:-dev}"
ASSUME_YES="${3:-}"

if [[ "$REGION" != "us-east-1" && "$REGION" != "us-west-2" ]]; then
  echo "Dung: $0 <us-east-1|us-west-2> [dev|prod] [-y]" >&2
  exit 1
fi
if [[ "$ENVIRONMENT" == "-y" ]]; then ENVIRONMENT="dev"; ASSUME_YES="-y"; fi
if [[ "$ENVIRONMENT" != "dev" && "$ENVIRONMENT" != "prod" ]]; then
  echo "Environment phai la dev hoac prod" >&2
  exit 1
fi

STACK_NAME="${PROJECT}-${ENVIRONMENT}"
aws_text() { aws "$@" --output text | tr -d '\r'; }

ACCOUNT_ID="$(aws_text sts get-caller-identity --query Account)"
echo "==> Account: ${ACCOUNT_ID} | Region: ${REGION} | Stack: ${STACK_NAME}"

STATUS="$(aws_text cloudformation describe-stacks --stack-name "$STACK_NAME" --region "$REGION" \
  --query 'Stacks[0].StackStatus' 2>/dev/null || true)"
if [[ -z "$STATUS" ]]; then
  echo "Stack ${STACK_NAME} khong ton tai o ${REGION}, khong can xoa."
  exit 0
fi

if [[ "$ASSUME_YES" != "-y" ]]; then
  read -r -p "Xoa stack ${STACK_NAME} (${STATUS}) o ${REGION}? Go 'yes' de xac nhan: " ANS
  [[ "$ANS" == "yes" ]] || { echo "Da huy."; exit 1; }
fi

echo "==> Dang xoa..."
aws cloudformation delete-stack --stack-name "$STACK_NAME" --region "$REGION"
if ! aws cloudformation wait stack-delete-complete --stack-name "$STACK_NAME" --region "$REGION"; then
  echo "XOA THAT BAI (DELETE_FAILED?). Cac su kien loi:" >&2
  aws cloudformation describe-stack-events --stack-name "$STACK_NAME" --region "$REGION" \
    --query "StackEvents[?contains(ResourceStatus,'FAILED')].[LogicalResourceId,ResourceStatusReason]" \
    --output text | tr -d '\r' | head -n 10 >&2 || true
  exit 1
fi
echo "==> DELETE_COMPLETE."

# Kiem tra nhanh: RDS khong de lai snapshot (US-4.2 / D7)
SNAPS="$(aws_text rds describe-db-snapshots --region "$REGION" \
  --query 'DBSnapshots[].DBSnapshotIdentifier')"
if [[ -z "$SNAPS" ]]; then
  echo "==> Khong con RDS snapshot nao."
else
  echo "CANH BAO: con snapshot: ${SNAPS}" >&2
fi
