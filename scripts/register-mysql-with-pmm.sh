#!/bin/bash
set -e

echo "=== Waiting for PMM Server to be fully ready ==="
sleep 30

echo "=== Registering MySQL instances with PMM ==="

# Register MySQL-1
echo "Registering MySQL-1 (192.168.100.21:3306)..."
curl -X POST http://localhost/v1/management/MySQL/Add \
  -H "Content-Type: application/json" \
  -d '{
    "node_name": "mysql-1-node",
    "service_name": "mysql-1",
    "address": "mysql-1",
    "port": 3306,
    "username": "pmm",
    "password": "pmm_password",
    "environment": "production",
    "cluster": "mysql-cluster"
  }' || echo "Note: API registration may require additional setup"

# Register MySQL-2
echo "Registering MySQL-2 (192.168.100.22:3306)..."
curl -X POST http://localhost/v1/management/MySQL/Add \
  -H "Content-Type: application/json" \
  -d '{
    "node_name": "mysql-2-node",
    "service_name": "mysql-2",
    "address": "mysql-2",
    "port": 3306,
    "username": "pmm",
    "password": "pmm_password",
    "environment": "production",
    "cluster": "mysql-cluster"
  }' || echo "Note: API registration may require additional setup"

# Register MySQL-3
echo "Registering MySQL-3 (192.168.100.23:3306)..."
curl -X POST http://localhost/v1/management/MySQL/Add \
  -H "Content-Type: application/json" \
  -d '{
    "node_name": "mysql-3-node",
    "service_name": "mysql-3",
    "address": "mysql-3",
    "port": 3306,
    "username": "pmm",
    "password": "pmm_password",
    "environment": "production",
    "cluster": "mysql-cluster"
  }' || echo "Note: API registration may require additional setup"

echo "=== MySQL instances registration complete ==="
