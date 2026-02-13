# MariaDB Vagrant Topologies

## Network
- Private network: 192.168.56.0/24
- Provider: libvirt private network
- All services must bind to the private IP.

## Common VM Settings
- OS: Ubuntu LTS
- RAM: 2048 MB
- CPUs: 2
- MariaDB port: 3306

## Credentials
- User: admin
- Password: mariadb

---

## Topologies

### 1. primary-replica (3 nodes)
- pr-primary: 192.168.56.11
- pr-replica-1: 192.168.56.12
- pr-replica-2: 192.168.56.13
