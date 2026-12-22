#!/usr/bin/env bash
set -euo pipefail
umask 077
install -d -m 700 /root/score8
cd /root/score8
if [[ ! -s db.pass ]]; then openssl rand -hex 24 >db.pass; fi
pw=$(cat db.pass)
[[ $pw =~ ^[0-9a-f]{48}$ ]]
if ! openssl verify -CAfile ca.pem -verify_hostname db.score.test server.pem >/dev/null 2>&1 || ! openssl x509 -in server.pem -checkend 86400 -noout >/dev/null 2>&1 || [[ ! -s server.key ]]; then
 openssl req -x509 -newkey rsa:3072 -nodes -days 365 -subj /CN=Score8-Lab-CA -addext basicConstraints=critical,CA:TRUE -keyout ca.key -out ca.pem
 openssl req -newkey rsa:2048 -nodes -subj /CN=db.score.test -keyout server.key -out server.csr
 printf '%s\n' 'subjectAltName=DNS:db.score.test,IP:10.42.2.10' 'extendedKeyUsage=serverAuth' 'basicConstraints=CA:FALSE' >ext
 openssl x509 -req -in server.csr -CA ca.pem -CAkey ca.key -CAcreateserial -days 180 -extfile ext -out server.pem
fi
openssl verify -CAfile ca.pem -verify_hostname db.score.test server.pem
for item in ca.pem server.pem server.key; do install -m 600 -o mysql -g mysql "$item" "/var/lib/mysql/score-$item"; done
cat >/etc/mysql/mysql.conf.d/zz-score.cnf <<'CONF'
[mysqld]
bind-address=10.42.2.10
require_secure_transport=ON
ssl_ca=/var/lib/mysql/score-ca.pem
ssl_cert=/var/lib/mysql/score-server.pem
ssl_key=/var/lib/mysql/score-server.key
CONF
chmod 644 /etc/mysql/mysql.conf.d/zz-score.cnf
systemctl restart mysql
mysql </home/azureuser/score8/schema.sql
mysql <<SQL
CREATE USER IF NOT EXISTS 'scoreapp'@'10.42.1.10' IDENTIFIED BY '$pw' REQUIRE SSL;
ALTER USER 'scoreapp'@'10.42.1.10' IDENTIFIED BY '$pw' REQUIRE SSL;
GRANT SELECT, INSERT, UPDATE, DELETE ON sungjuk.score TO 'scoreapp'@'10.42.1.10';
SELECT @@require_secure_transport;
SHOW GRANTS FOR 'scoreapp'@'10.42.1.10';
SQL
