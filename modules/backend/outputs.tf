output "state_bucket_name" {
  description = "Nome do bucket S3 criado para o state remoto"
  value       = aws_s3_bucket.terraform_state.id
}

output "lock_table_name" {
  description = "Nome da tabela DynamoDB criada para lock do state"
  value       = aws_dynamodb_table.terraform_lock.name
}
