variable "state_bucket_name" {
  description = "Nome do bucket S3 usado para armazenar o state remoto do Terraform (deve ser globalmente único)"
  type        = string
}

variable "lock_table_name" {
  description = "Nome da tabela DynamoDB usada para lock do state"
  type        = string
  default     = "terraform-locks"
}

variable "tags" {
  description = "Tags padrão aplicadas aos recursos de bootstrap"
  type        = map(string)
  default = {
    Project   = "eks-cloud-native"
    ManagedBy = "terraform"
  }
}
