output "state_bucket_name" {
  description = "Nome do bucket S3 criado para o state remoto"
  value       = module.backend.state_bucket_name
}

output "lock_table_name" {
  description = "Nome da tabela DynamoDB criada para lock do state"
  value       = module.backend.lock_table_name
}
