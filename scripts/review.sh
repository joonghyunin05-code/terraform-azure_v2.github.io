#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
mode=${1:?create or delete}
case $mode in create|delete) ;; *) exit 2;; esac
sub=$(az account show --query id -o tsv)
[[ -n "$sub" && "$sub" == "${ARM_SUBSCRIPTION_ID:?}" ]]
plan=$mode.tfplan
terraform show -json "$plan" | python3 scripts/plan.py "$mode"
rg=$(terraform show -json "$plan" | python3 -c '
import json,sys
p=json.load(sys.stdin)
r=next(r for r in p["resource_changes"] if r["address"]=="azurerm_resource_group.lab")["change"]
print((r["after"] or r["before"])["name"])')
[[ $rg =~ ^rg-tf-score-[a-z0-9]{3,16}$ ]]
exists=$(az group exists -n "$rg" --subscription "$sub")
if [[ $mode == create ]]; then
 [[ $exists == false ]]
else
 [[ $exists == true && "$rg" == "$(terraform output -raw resource_group)" ]]
 id=$(az group show -n "$rg" --query id -o tsv)
 stateid=$(terraform output -raw resource_group)
 [[ $stateid == "$rg" ]]
 terraform show -json "$plan" | python3 -c '
import json,sys
a=next(r for r in json.load(sys.stdin)["resource_changes"] if r["address"]=="azurerm_resource_group.lab")
if a["change"]["before"]["id"].lower()!=sys.argv[1].lower(): sys.exit("STOP group ID")' "$id"
 az resource list -g "$rg" -o table
fi
echo "$sub / $mode / $rg"
read -rp "비용과 전체 대상 확인 후 위 그룹명 입력 > " confirm
[[ "$confirm" == "$rg" ]]
terraform apply "$plan"
