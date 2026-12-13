#!/usr/bin/env bash
# Traz para o state local os recursos de backend que já existem na conta.
# O state deste repositório é local, então numa máquina nova (ou no GitHub
# Actions) o Terraform não sabe que o bucket e a tabela já foram criados.
# Uso: scripts/import-existing.sh <bucket> <tabela>   (dentro de environments/<env>)
set -euo pipefail

bucket="$1"
table="$2"

import() {
  local addr="$1" id="$2"
  if terraform state show "$addr" >/dev/null 2>&1; then
    echo "já no state: $addr"
  else
    terraform import -input=false "$addr" "$id"
  fi
}

if aws s3api head-bucket --bucket "$bucket" 2>/dev/null; then
  import module.backend.aws_s3_bucket.terraform_state "$bucket"
  import module.backend.aws_s3_bucket_versioning.terraform_state "$bucket"
  import module.backend.aws_s3_bucket_server_side_encryption_configuration.terraform_state "$bucket"
  import module.backend.aws_s3_bucket_public_access_block.terraform_state "$bucket"
else
  echo "bucket $bucket não existe"
fi

if aws dynamodb describe-table --table-name "$table" >/dev/null 2>&1; then
  import module.backend.aws_dynamodb_table.terraform_lock "$table"
else
  echo "tabela $table não existe"
fi
