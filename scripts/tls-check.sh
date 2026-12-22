#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
ssh -F .run/ssh score-web 'sudo bash -s' <<'REMOTE'
set -euo pipefail
umask 077
cfg=$(mktemp /run/score8.XXXXXX)
trap 'rm -f "$cfg"' EXIT
{
 echo '[client]'
 echo 'user=scoreapp'
 printf 'password=%s\n' "$(cat /etc/score8/db.pass)"
} > "$cfg"
mysql --defaults-extra-file="$cfg" --protocol=TCP \
 --host=db.score.test --port=3306 --ssl-mode=VERIFY_IDENTITY \
 --ssl-ca=/etc/score8/ca.pem --database=sungjuk --table \
 -e "SELECT CURRENT_USER(), DATABASE();
 SHOW SESSION STATUS LIKE 'Ssl_version';
 SHOW SESSION STATUS LIKE 'Ssl_cipher';
 SELECT COUNT(*) AS student_count FROM score;"
REMOTE
