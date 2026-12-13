variable "aws_region" {
  description = "Região AWS onde os recursos de backend serão criados"
  type        = string
  default     = "us-east-1"
}

variable "state_bucket_name" {
  description = "Nome do bucket S3 usado para armazenar o state remoto do Terraform (deve ser globalmente único)"
  type        = string
  default     = "k8-tech-challenge-stack-tfstate-dev"
}

variable "lock_table_name" {
  description = "Nome da tabela DynamoDB usada para lock do state"
  type        = string
  default     = "terraform-locks-dev"
}

variable "tags" {
  description = "Tags padrão aplicadas aos recursos de bootstrap"
  type        = map(string)
  default = {
    Project     = "tech-challenge"
    Environment = "dev"
    ManagedBy   = "terraform"
  }
}
