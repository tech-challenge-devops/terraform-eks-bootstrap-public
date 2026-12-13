provider "aws" {
  region = var.aws_region
}

module "backend" {
  source = "../../modules/backend"

  state_bucket_name = var.state_bucket_name
  lock_table_name   = var.lock_table_name
  tags              = var.tags
}
