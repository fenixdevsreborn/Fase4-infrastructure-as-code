# Bootstrap Terraform State

## Pré-requisitos

- AWS CLI v2 instalada e configurada
- Terraform >= 1.5
- Conta AWS com permissões administrativas

## Passo 1: Fazer Bootstrap do State Remoto

O bootstrap cria o S3 bucket e a tabela DynamoDB para armazenar o Terraform state de forma segura e com locking.

```bash
cd infrastructure-as-code/terraform/bootstrap

terraform init
terraform apply