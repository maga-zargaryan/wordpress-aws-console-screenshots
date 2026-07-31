#!/bin/bash

REGION="eu-west-1"
SECRET_ID='rds!db-4feb0c6f-ca6b-4d98-899b-fe68da2e7918'
EFS_FS_ID="fs-07253c4469c6d9e22"
RDS_ENDPOINT="wp-database.cpgiwo6qmj5b.eu-west-1.rds.amazonaws.com"
DB_NAME="wordpress"

dnf update -y
dnf install -y httpd wget php php-mysqli php-fpm jq amazon-efs-utils

SECRET_JSON=$(aws secretsmanager get-secret-value --secret-id "$SECRET_ID" --region $REGION --query SecretString --output text)
DB_USER=$(echo $SECRET_JSON | jq -r .username)
DB_PASS=$(echo $SECRET_JSON | jq -r .password)

cd /var/www/html || exit
wget https://wordpress.org/latest.tar.gz
tar -xzf latest.tar.gz
cp -r wordpress/* .
rm -rf wordpress latest.tar.gz

mkdir -p /var/www/html/wp-content/uploads
echo "${EFS_FS_ID}:/ /var/www/html/wp-content/uploads efs _netdev,noresvport,tls,iam 0 0" >> /etc/fstab
mount -a -t efs defaults

cp wp-config-sample.php wp-config.php
sed -i "s/database_name_here/$DB_NAME/" wp-config.php
sed -i "s/username_here/$DB_USER/" wp-config.php
sed -i "s/password_here/$DB_PASS/" wp-config.php
sed -i "s/localhost/$RDS_ENDPOINT/" wp-config.php

cat <<EOF >> wp-config.php
define('WP_HOME', 'http://margarita.c-loud.am');
define('WP_SITEURL', 'http://margarita.c-loud.am');
EOF

chown -R apache:apache /var/www/html
chmod -R 755 /var/www/html
systemctl enable httpd
systemctl start httpd

if mountpoint -q /var/www/html/wp-content/uploads; then
    echo "==============================================="
    echo "[EFS-CHECK] SUCCESS: EFS is mounted perfectly!"
    echo "==============================================="
else
    echo "==============================================="
    echo "[EFS-CHECK] FAILED: EFS is not mounted."
    echo "==============================================="
fi