#!/bin/bash
set -e

echo "=== Updating system ==="
apt-get update
apt-get upgrade -y

echo "=== Installing Docker ==="
apt-get install -y docker.io docker-compose curl wget

echo "=== Starting Docker ==="
systemctl start docker
systemctl enable docker

echo "=== Pulling PMM Server image ==="
docker pull percona/pmm-server:latest

echo "=== Starting PMM Server container ==="
docker run -d \
  --name pmm-server \
  --restart always \
  -p 80:80 \
  -p 443:443 \
  -v pmm-data:/srv \
  percona/pmm-server:latest

echo "=== Waiting for PMM Server to start ==="
sleep 30

echo "=== Checking PMM Server status ==="
docker ps | grep pmm-server

echo "=== PMM Server provisioning complete ==="
echo "PMM Server is accessible at: http://192.168.56.60"
echo "Default credentials: admin / admin"
