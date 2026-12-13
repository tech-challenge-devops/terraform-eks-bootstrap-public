#!/usr/bin/env bash
# Apaga o backend de state de um ambiente: todas as versões dos objetos do
# bucket, o bucket e a tabela de lock.
#
# O bucket tem prevent_destroy no Terraform (de propósito: perder o state de um
# ambiente que ainda existe deixa recursos órfãos na AWS), por isso o destroy
# é feito por aqui, e só se o state do ambiente estiver vazio.
#
# Uso: scripts/destroy-backend.sh <bucket> <tabela> [--force]
set -euo pipefail

bucket="$1"
table="$2"
force="${3:-}"
state_key="${STATE_KEY:-eks/terraform.tfstate}"

if aws s3api head-bucket --bucket "$bucket" 2>/dev/null; then
  if [ "$force" != "--force" ] && aws s3api head-object --bucket "$bucket" --key "$state_key" >/dev/null 2>&1; then
    resources=$(aws s3 cp "s3://$bucket/$state_key" - | python3 -c 'import json,sys; print(len(json.load(sys.stdin).get("resources", [])))')
    if [ "$resources" != "0" ]; then
      echo "::error::O state $state_key ainda tem $resources recursos. Rode antes o destroy do ambiente no terraform-eks-infra (ou use --force)."
      exit 1
    fi
  fi

  echo "Esvaziando s3://$bucket (todas as versões)..."
  while true; do
    batch=$(aws s3api list-object-versions --bucket "$bucket" --max-items 500 --output json \
      --query '{Objects: [Versions, DeleteMarkers][][].{Key: Key, VersionId: VersionId}}')
    count=$(printf '%s' "$batch" | python3 -c 'import json,sys; print(len(json.load(sys.stdin)["Objects"] or []))')
    [ "$count" = "0" ] && break
    printf '%s' "$batch" | python3 -c 'import json,sys; d=json.load(sys.stdin); d["Quiet"]=True; print(json.dumps(d))' > /tmp/delete.json
    aws s3api delete-objects --bucket "$bucket" --delete file:///tmp/delete.json >/dev/null
  done
  aws s3api delete-bucket --bucket "$bucket"
  echo "Bucket $bucket apagado."
else
  echo "Bucket $bucket não existe."
fi

if aws dynamodb describe-table --table-name "$table" >/dev/null 2>&1; then
  aws dynamodb delete-table --table-name "$table" >/dev/null
  aws dynamodb wait table-not-exists --table-name "$table"
  echo "Tabela $table apagada."
else
  echo "Tabela $table não existe."
fi
