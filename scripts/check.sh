#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
if grep -n TODO model.tf compute.tf app/* cloud/*; then echo '미완성 항목을 수정하고 TODO 주석을 지우세요.'; exit 1; fi
function check_line() {
 if ! tr -d '[:space:]' < "$1" | grep -F "$2" >/dev/null; then
   echo "$1 · 과제 $3 표현을 다시 확인하세요." >&2
   exit 1
 fi
}
check_line model.tf 'db=2}' 1
check_line model.tf 'db=["22","3306"]' 2
check_line cloud/web.yml 'php-mysql' 3
check_line app/schema.sql 'ROUND((kor+eng+math)/3,2)' 4
check_line app/connect.php 'PDO::MYSQL_ATTR_SSL_VERIFY_SERVER_CERT=>true' 5
check_line app/index.php 'DELETEFROMscoreWHEREstudent_no=?' 6
terraform fmt -check
for f in scripts/*.sh deploy.sh launch.sh; do bash -n "$f"; done
echo 'PASS source checks'
