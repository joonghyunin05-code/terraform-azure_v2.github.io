#!/usr/bin/env bash
set -euo pipefail
cd /home/azureuser/score8
php -l index.php
php -l connect.php
grep -q '^10\.42\.2\.10 db\.score\.test$' /etc/hosts || echo '10.42.2.10 db.score.test' >> /etc/hosts
install -d -m 755 /var/www/score8
install -m 644 index.php /var/www/score8/
install -m 640 -g www-data connect.php /etc/score8/
cat >/etc/apache2/sites-available/score8.conf <<'CONF'
<VirtualHost 127.0.0.1:80>
 DocumentRoot /var/www/score8
 <Directory /var/www/score8>
  Options -Indexes
  AllowOverride None
  Require local
 </Directory>
</VirtualHost>
CONF
printf 'Listen 127.0.0.1:80\n' >/etc/apache2/ports.conf
a2dissite 000-default
a2ensite score8
apache2ctl configtest
systemctl restart apache2
sudo -u www-data php -r 'require "/etc/score8/connect.php"; echo "TLS ".$tls.PHP_EOL;'
curl -fsS http://127.0.0.1/ >/dev/null
