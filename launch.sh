#!/usr/bin/env bash
# After completing the six tasks and preparing terraform.tfvars.
set -euo pipefail
cd "$(dirname "$0")"
umask 077
bash scripts/check.sh
bash scripts/local.sh
sub=$(az account show --query id -o tsv)
[[ -n $sub && $sub == "${ARM_SUBSCRIPTION_ID:?select the subscription first}" ]]
terraform init -input=false
terraform validate
terraform plan -input=false -out=create.tfplan
terraform show -json create.tfplan | python3 scripts/plan.py create
terraform show create.tfplan
rg=$(terraform console <<<'local.group_name' | tr -d '"')
[[ $rg == rg-tf-score-* && $(az group exists -n "$rg") == false ]]
echo "Subscription $sub / Group $rg"
read -rp "배포 비용과 계획을 확인한 후 그룹명을 입력하세요 > " confirm
[[ "$confirm" == "$rg" ]]
terraform apply create.tfplan
bash deploy.sh config
for vm in ubuntu-web ubuntu-db; do
 echo "$vm"
 az vm run-command invoke -g "$rg" -n "$vm" --command-id RunShellScript --scripts 'for f in /etc/ssh/ssh_host_*_key.pub; do ssh-keygen -lf "$f"; done' --query 'value[0].message' -o tsv
done
bash deploy.sh all
