# Percona Monitoring and Management (PMM) Setup Guide

## Overview
This setup provides a complete PMM environment with 3 MySQL 8.0 servers for testing query analytics features.

## Architecture

### Services
- **PMM Server**: Percona Monitoring and Management server (latest)
- **MySQL-1**: MySQL 8.0 instance (Server ID: 1)
- **MySQL-2**: MySQL 8.0 instance (Server ID: 2)
- **MySQL-3**: MySQL 8.0 instance (Server ID: 3)

### Network
- Docker network: `pmm_pmm-network` (192.168.100.0/24)
- PMM Server: 192.168.100.10
- MySQL-1: 192.168.100.21 (Port 3311 on host)
- MySQL-2: 192.168.100.22 (Port 3312 on host)
- MySQL-3: 192.168.100.23 (Port 3313 on host)

## Quick Start

### 1. Start the Environment
```bash
cd /home/thien/workspace/pmm
docker-compose -f docker-compose.yml up -d
```

### 2. Verify Services
```bash
docker-compose -f docker-compose.yml ps
```

All containers should show as "healthy" or "up".

### 3. Access PMM Web UI
- **URL**: http://localhost
- **Default Credentials**: admin / admin
- **Note**: PMM may take 2-3 minutes to fully initialize

### 4. Verify MySQL Connectivity
```bash
# Test MySQL-1
mysql -h 127.0.0.1 -P 3311 -u root -proot_password -e "SELECT VERSION();"

# Test MySQL-2
mysql -h 127.0.0.1 -P 3312 -u root -proot_password -e "SELECT VERSION();"

# Test MySQL-3
mysql -h 127.0.0.1 -P 3313 -u root -proot_password -e "SELECT VERSION();"
```

## MySQL Credentials

### Root User
- **Username**: root
- **Password**: root_password

### PMM Monitoring User
- **Username**: pmm
- **Password**: pmm_password
- **Permissions**: SELECT, PROCESS, REPLICATION CLIENT, REPLICATION SLAVE

## Registering MySQL Instances with PMM

### Via PMM Web UI (Recommended)

1. **Open PMM Dashboard**
   - Navigate to http://localhost
   - Login with admin / admin

2. **Add MySQL Service**
   - Go to **Configuration** → **Integrations** → **MySQL**
   - Click **Add Service**
   - Fill in the following details:

   **For MySQL-1:**
   - Service Name: `mysql-1`
   - Hostname: `mysql-1` (or `127.0.0.1`)
   - Port: `3306` (or `3311` if connecting from host)
   - Username: `pmm`
   - Password: `pmm_password`
   - Environment: `production`

   **For MySQL-2:**
   - Service Name: `mysql-2`
   - Hostname: `mysql-2` (or `127.0.0.1`)
   - Port: `3306` (or `3312` if connecting from host)
   - Username: `pmm`
   - Password: `pmm_password`
   - Environment: `production`

   **For MySQL-3:**
   - Service Name: `mysql-3`
   - Hostname: `mysql-3` (or `127.0.0.1`)
   - Port: `3306` (or `3313` if connecting from host)
   - Username: `pmm`
   - Password: `pmm_password`
   - Environment: `production`

3. **Verify Registration**
   - Go to **Inventory** → **Services**
   - You should see all three MySQL services listed

### Via PMM Client (Alternative)

If PMM Client is installed on the host:

```bash
# Configure PMM Client
pmm-admin config --server-insecure-tls --server-address=localhost admin admin

# Add MySQL instances
pmm-admin add mysql --username=pmm --password=pmm_password --host=127.0.0.1 --port=3311 --service-name=mysql-1
pmm-admin add mysql --username=pmm --password=pmm_password --host=127.0.0.1 --port=3312 --service-name=mysql-2
pmm-admin add mysql --username=pmm --password=pmm_password --host=127.0.0.1 --port=3313 --service-name=mysql-3

# Verify registration
pmm-admin list
```

## Testing Query Analytics

### 1. Generate Sample Queries
Run queries against the MySQL instances to populate the slow query log:

```bash
# Connect to MySQL-1
mysql -h 127.0.0.1 -P 3311 -u root -proot_password test_db

# Run sample queries
SELECT * FROM users WHERE id = 1;
SELECT * FROM orders WHERE user_id = 1;
SELECT u.name, COUNT(o.id) as order_count 
FROM users u 
LEFT JOIN orders o ON u.id = o.user_id 
GROUP BY u.id;

# Run a slow query (will be captured)
SELECT SLEEP(1) FROM users;
```

### 2. View Query Analytics
- Go to **Query Analytics** in PMM Dashboard
- You should see queries from all three MySQL instances
- Click on individual queries to see:
  - Query execution time
  - Number of calls
  - Rows examined
  - Lock time
  - Full query text

### 3. Monitor Metrics
- Go to **Dashboards** → **MySQL Instances**
- View real-time metrics for each MySQL instance:
  - Connections
  - QPS (Queries Per Second)
  - Slow queries
  - Replication status (if applicable)

## Database Schema

### Tables
- **users**: User information with timestamps
- **orders**: Order records linked to users
- **products**: Product catalog

### Sample Data
- 4 users (Alice, Bob, Charlie, Diana)
- 4 products (Laptop, Mouse, Keyboard, Monitor)
- 4 orders across different users

## Stopping the Environment

```bash
docker-compose -f docker-compose.yml down
```

To also remove volumes:
```bash
docker-compose -f docker-compose.yml down -v
```

## Troubleshooting

### PMM Server Not Responding
- Wait 2-3 minutes for full initialization
- Check logs: `docker logs pmm-server`
- Verify port 80 is not in use: `lsof -i :80`

### MySQL Connection Issues
- Verify containers are running: `docker-compose ps`
- Check MySQL logs: `docker logs mysql-1` (or mysql-2, mysql-3)
- Test connectivity: `mysql -h 127.0.0.1 -P 3311 -u root -proot_password -e "SELECT 1;"`

### Query Analytics Not Showing Data
- Ensure slow query log is enabled (configured in docker-compose.yml)
- Run some queries to generate data
- Wait 30-60 seconds for data to be collected
- Check PMM agent status in the web UI

## Performance Tuning

### Enable Query Profiling
```sql
SET GLOBAL slow_query_log = 'ON';
SET GLOBAL long_query_time = 0;
SET GLOBAL log_queries_not_using_indexes = 'ON';
```

### Monitor Slow Queries
```sql
SELECT * FROM mysql.slow_log ORDER BY start_time DESC LIMIT 10;
```

## Additional Resources
- [PMM Documentation](https://docs.percona.com/percona-monitoring-and-management/)
- [MySQL Documentation](https://dev.mysql.com/doc/)
- [Query Analytics Guide](https://docs.percona.com/percona-monitoring-and-management/get-started/query-analytics.html)
