# terraform-eks-bootstrap

Cria a infraestrutura de backend remoto do Terraform (bucket S3 + tabela
DynamoDB para lock via `LockID`) usada pelo repositório `terraform-eks-infra`,
com um ambiente isolado por estágio: **dev**, **hml** e **prd**.

Cada ambiente cria seu **próprio** bucket e tabela — isolamento de blast radius
entre estágios. Cada `environments/<env>` mantém seu **próprio state, local**
(é intencional: o backend remoto que ele cria ainda não existe no momento em
que ele mesmo é aplicado).

## Estrutura

```
modules/backend/        # Recursos reutilizáveis: S3 bucket + DynamoDB table
environments/
  dev/
  hml/
  prd/
.github/workflows/       # CI (fmt, validate, tflint, checkov) e plan/apply/destroy
scripts/                 # import dos recursos existentes e destroy do backend
```

## Uso

```bash
cd environments/dev   # ou hml / prd
terraform init
terraform apply
```

Os nomes de bucket/tabela já têm defaults por ambiente
(`k8-tech-challenge-stack-tfstate-<env>` / `terraform-locks-<env>`); ajuste via
`-var` ou `terraform.tfvars` se quiser outros nomes.

## Deploy e destroy pelo GitHub Actions

`.github/workflows/terraform-deploy.yml` roda manualmente (Actions →
*Bootstrap (plan / apply / destroy)*), escolhendo o ambiente e a ação.

- **plan / apply**: como o state é local, o workflow primeiro importa o bucket
  e a tabela que já existem (`scripts/import-existing.sh`). Assim um `apply`
  repetido não tenta recriar nada.
- **destroy**: exige a confirmação `destroy-<ambiente>`. O bucket tem
  `prevent_destroy`, então o destroy é feito por `scripts/destroy-backend.sh`:
  apaga todas as versões dos objetos, o bucket e a tabela de lock. Ele **recusa**
  se o state do ambiente (`eks/terraform.tfstate`) ainda tiver recursos; rode
  antes o destroy do ambiente no `terraform-eks-infra`. A opção `force` ignora
  essa checagem.

Ordem para desmontar tudo: destroy do ambiente no `terraform-eks-infra` →
destroy do bootstrap do mesmo ambiente.

Secrets: `AWS_ACCESS_KEY_ID`, `AWS_SECRET_ACCESS_KEY` (e `AWS_SESSION_TOKEN` no
AWS Academy).

Localmente:

```bash
scripts/destroy-backend.sh k8-tech-challenge-stack-tfstate-dev terraform-locks-dev
```

## CI (GitHub Actions)

`.github/workflows/terraform-ci.yml` roda em PRs e pushes para `main`:

- `terraform fmt -check -recursive`
- `terraform init -backend=false` + `terraform validate` para cada ambiente
- `tflint`
- `checkov` (scan de segurança, `soft_fail: true` por enquanto)

## Outputs (por ambiente)

- `state_bucket_name`
- `lock_table_name`

Use esses valores para preencher o `backend.hcl` do ambiente correspondente em
`terraform-eks-infra`.
