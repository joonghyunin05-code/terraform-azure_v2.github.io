#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
umask 077
bash scripts/check.sh
mkdir -p .run
cfg="$PWD/.run/ssh"
ip=$(terraform output -raw web_ip)
db=$(terraform output -raw db_ip)
key=$(terraform output -raw key_path)
[[ $db == 10.42.2.10 && -f $key && $ip =~ ^[0-9.]+$ ]]
cat >"$cfg" <<CFG
Host score-web
 HostName $ip
Host score-db
 HostName $db
 ProxyJump score-web
Host score-web score-db
 User azureuser
 IdentityFile "$key"
 IdentitiesOnly yes
 UserKnownHostsFile "$PWD/.run/known_hosts"
 StrictHostKeyChecking ask
 ConnectTimeout 15
 ServerAliveInterval 30
CFG
function remote_score() { ssh -F "$cfg" "$@"; }
function wait_score() {
 local h=$1
 for n in {1..30}; do
  if remote_score "$h" true; then
   remote_score "$h" 'sudo cloud-init status --wait && mkdir -p ~/score8'
   return
  fi
  sleep 5
 done
 return 1
}
function setup_db() {
 wait_score score-web
 wait_score score-db
 scp -F "$cfg" scripts/db.sh app/schema.sql score-db:score8/
 remote_score score-db 'sudo bash /home/azureuser/score8/db.sh'
}
function setup_web() {
 wait_score score-web
 scp -F "$cfg" scripts/web.sh app/index.php app/connect.php tests/smoke.py score-web:score8/
 remote_score score-web 'sudo install -d -m 750 -g www-data /etc/score8'
 for item in ca.pem db.pass; do
  remote_score score-db "sudo cat /root/score8/$item" | remote_score score-web "sudo install -m 640 -g www-data /dev/stdin /etc/score8/$item"
 done
 remote_score score-web 'sudo bash /home/azureuser/score8/web.sh'
}
function verify_score() { remote_score score-web 'python3 ~/score8/smoke.py'; }
case "${1:-all}" in
 config) echo "$cfg";;
 db) setup_db;;
 web) setup_web;;
 test) verify_score;;
 all) setup_db; setup_web; verify_score;;
 *) echo 'Usage: bash deploy.sh [config|db|web|test|all]'; exit 2;;
esac
