#!/bin/bash
set -e

HOSTNAME=$1
PRIVATE_IP=$2

echo "=== Provisioning MySQL on $HOSTNAME ($PRIVATE_IP) ==="

echo "=== Updating system ==="
apt-get update
apt-get upgrade -y

echo "=== Installing MySQL 8.0 ==="
apt-get install -y mysql-server

echo "=== Configuring MySQL to bind to private IP ==="
cat > /etc/mysql/mysql.conf.d/99-custom.cnf <<EOF
[mysqld]
bind-address = $PRIVATE_IP
server-id = $(echo $PRIVATE_IP | awk -F. '{print $4}')
log_bin = /var/log/mysql/mysql-bin.log
binlog_format = ROW
default_authentication_plugin = mysql_native_password
EOF

echo "=== Starting MySQL service ==="
systemctl restart mysql
systemctl enable mysql

echo "=== Waiting for MySQL to start ==="
sleep 5

echo "=== Creating PMM monitoring user ==="
mysql -u root <<MYSQL_EOF
CREATE USER IF NOT EXISTS 'pmm'@'%' IDENTIFIED BY 'pmm_password';
GRANT SELECT, PROCESS, REPLICATION CLIENT, REPLICATION SLAVE ON *.* TO 'pmm'@'%';
GRANT SELECT ON performance_schema.* TO 'pmm'@'%';
GRANT SELECT ON mysql.* TO 'pmm'@'%';
FLUSH PRIVILEGES;
MYSQL_EOF

echo "=== Creating test database and tables for query analytics ==="
mysql -u root <<MYSQL_EOF
CREATE DATABASE IF NOT EXISTS test_db;
USE test_db;
CREATE TABLE IF NOT EXISTS users (
  id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(100),
  email VARCHAR(100),
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
CREATE TABLE IF NOT EXISTS orders (
  id INT AUTO_INCREMENT PRIMARY KEY,
  user_id INT,
  amount DECIMAL(10, 2),
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
INSERT INTO users (name, email) VALUES ('User 1', 'user1@example.com');
INSERT INTO users (name, email) VALUES ('User 2', 'user2@example.com');
INSERT INTO orders (user_id, amount) VALUES (1, 100.00);
INSERT INTO orders (user_id, amount) VALUES (2, 200.00);
MYSQL_EOF

echo "=== Installing PMM Client ==="
apt-get install -y pmm2-client

echo "=== Registering with PMM Server ==="
pmm-admin config --server-insecure-tls --server-address=192.168.56.60 admin admin

echo "=== Adding MySQL instance to PMM ==="
pmm-admin add mysql \
  --username=pmm \
  --password=pmm_password \
  --host=$PRIVATE_IP \
  --port=3306 \
  --service-name=$HOSTNAME

echo "=== Enabling slow query log ==="
mysql -u root <<MYSQL_EOF
SET GLOBAL slow_query_log = 'ON';
SET GLOBAL long_query_time = 0;
SET GLOBAL log_queries_not_using_indexes = 'ON';
MYSQL_EOF

echo "=== MySQL provisioning complete on $HOSTNAME ==="
echo "MySQL is accessible at: $PRIVATE_IP:3306"
echo "PMM monitoring user: pmm / pmm_password"
