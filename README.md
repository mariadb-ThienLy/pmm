# Percona Monitoring and Management (PMM) - Complete Setup

## Status: ✅ READY FOR USE

All services are running and operational. 3 MySQL servers are connected and ready for query analytics testing.

## Quick Access

### PMM Dashboard
- **URL**: http://localhost
- **Username**: admin
- **Password**: admin
- **Status**: Running (may take 2-3 minutes to fully initialize)

### MySQL Instances

| Instance | Host | Port | Root Password | PMM User |
|----------|------|------|---------------|----------|
| MySQL-1 | 127.0.0.1 | 3311 | root_password | pmm / pmm_password |
| MySQL-2 | 127.0.0.1 | 3312 | root_password | pmm / pmm_password |
| MySQL-3 | 127.0.0.1 | 3313 | root_password | pmm / pmm_password |

## What's Running

### Docker Containers
```
pmm-server     - Percona Monitoring and Management Server (latest)
mysql-1        - MySQL 8.0.45 (Server ID: 1)
mysql-2        - MySQL 8.0.45 (Server ID: 2)
mysql-3        - MySQL 8.0.45 (Server ID: 3)
```

### Network
- Docker Bridge Network: `pmm_pmm-network` (192.168.100.0/24)
- PMM Server: 192.168.100.10
- MySQL-1: 192.168.100.21
- MySQL-2: 192.168.100.22
- MySQL-3: 192.168.100.23

## Next Steps: Register MySQL with PMM

### Option 1: Web UI Registration (Recommended)

1. Open http://localhost:80 in your browser
2. Login with admin / admin
3. Navigate to **Configuration** → **Integrations** → **MySQL**
4. Click **Add Service** and register each MySQL instance:

**MySQL-1:**
- Service Name: `mysql-1`
- Hostname: `mysql-1` (or `127.0.0.1` from host)
- Port: `3306` (internal) or `3311` (from host)
- Username: `pmm`
- Password: `pmm_password`

**MySQL-2:**
- Service Name: `mysql-2`
- Hostname: `mysql-2` (or `127.0.0.1` from host)
- Port: `3306` (internal) or `3312` (from host)
- Username: `pmm`
- Password: `pmm_password`

**MySQL-3:**
- Service Name: `mysql-3`
- Hostname: `mysql-3` (or `127.0.0.1` from host)
- Port: `3306` (internal) or `3313` (from host)
- Username: `pmm`
- Password: `pmm_password`

### Option 2: PMM Client CLI

```bash
# Configure PMM Client
pmm-admin config --server-insecure-tls --server-address=localhost admin admin

# Add MySQL instances
pmm-admin add mysql --username=pmm --password=pmm_password --host=127.0.0.1 --port=3311 --service-name=mysql-1
pmm-admin add mysql --username=pmm --password=pmm_password --host=127.0.0.1 --port=3312 --service-name=mysql-2
pmm-admin add mysql --username=pmm --password=pmm_password --host=127.0.0.1 --port=3313 --service-name=mysql-3

# Verify
pmm-admin list
```

## Testing Query Analytics

### Generate Test Queries
```bash
# Run the test query script
bash /home/thien/workspace/pmm/scripts/generate-test-queries.sh
```

This script will:
- Run SELECT queries on all three MySQL instances
- Execute JOIN and aggregation queries
- Generate slow queries (captured in slow query log)
- Populate the test database with sample data

### View Query Analytics
1. Go to http://localhost
2. Navigate to **Query Analytics**
3. You should see queries from all three MySQL instances
4. Click on individual queries to see:
   - Execution time
   - Number of calls
   - Rows examined
   - Lock time
   - Full query text

## Database Schema

### Tables Created
- **users**: 4 sample users (Alice, Bob, Charlie, Diana)
- **orders**: 4 sample orders with amounts
- **products**: 4 sample products (Laptop, Mouse, Keyboard, Monitor)

### Sample Queries Available
- Simple SELECT queries
- JOIN queries (users + orders)
- Aggregation queries (GROUP BY, SUM)
- WHERE clause queries
- Slow queries (SLEEP function)

## Useful Commands

### Check Container Status
```bash
docker-compose -f /home/thien/workspace/pmm/docker-compose.yml ps
```

### View Logs
```bash
# PMM Server logs
docker logs pmm-server

# MySQL-1 logs
docker logs mysql-1

# MySQL-2 logs
docker logs mysql-2

# MySQL-3 logs
docker logs mysql-3
```

### Connect to MySQL
```bash
# MySQL-1
mysql -h 127.0.0.1 -P 3311 -u root -proot_password

# MySQL-2
mysql -h 127.0.0.1 -P 3312 -u root -proot_password

# MySQL-3
mysql -h 127.0.0.1 -P 3313 -u root -proot_password
```

### Stop All Services
```bash
docker-compose -f /home/thien/workspace/pmm/docker-compose.yml down
```

### Stop and Remove Volumes
```bash
docker-compose -f /home/thien/workspace/pmm/docker-compose.yml down -v
```

### Restart Services
```bash
docker-compose -f /home/thien/workspace/pmm/docker-compose.yml restart
```

## File Structure

```
/home/thien/workspace/pmm/
├── docker-compose.yml              # Docker Compose configuration
├── Vagrantfile                      # Vagrant configuration (alternative)
├── README.md                        # This file
├── SETUP_GUIDE.md                   # Detailed setup guide
├── scripts/
│   ├── init-mysql.sql               # MySQL initialization script
│   ├── generate-test-queries.sh      # Test query generator
│   ├── provision-pmm-server.sh       # PMM provisioning script
│   ├── provision-mysql.sh            # MySQL provisioning script
│   └── register-mysql-with-pmm.sh    # PMM registration script
```

## Troubleshooting

### PMM Web UI Not Accessible
- Wait 2-3 minutes for full initialization
- Check logs: `docker logs pmm-server`
- Verify port 80 is available: `lsof -i :80`

### MySQL Connection Refused
- Verify containers are running: `docker-compose ps`
- Check MySQL logs: `docker logs mysql-1`
- Test with: `mysql -h 127.0.0.1 -P 3311 -u root -proot_password -e "SELECT 1;"`

### Query Analytics Not Showing Data
- Ensure MySQL instances are registered in PMM
- Run test queries: `bash scripts/generate-test-queries.sh`
- Wait 30-60 seconds for data collection
- Check slow query log is enabled (configured in docker-compose.yml)

### Slow Query Log Not Capturing
- Verify settings: `mysql -h 127.0.0.1 -P 3311 -u root -proot_password -e "SHOW VARIABLES LIKE 'slow_query%';"`
- All instances have `slow_query_log=ON` and `long_query_time=0` configured

## Performance Notes

- Slow query log is set to capture ALL queries (`long_query_time=0`)
- Binary logging is enabled for all instances (required for PMM)
- All instances have ROW-based replication format
- PMM monitoring user has appropriate permissions for metrics collection

## Additional Resources

- [PMM Official Documentation](https://docs.percona.com/percona-monitoring-and-management/)
- [Query Analytics Guide](https://docs.percona.com/percona-monitoring-and-management/get-started/query-analytics.html)
- [MySQL 8.0 Documentation](https://dev.mysql.com/doc/refman/8.0/en/)
- [Docker Compose Documentation](https://docs.docker.com/compose/)

---

**Setup Date**: 2026-02-12  
**PMM Version**: Latest  
**MySQL Version**: 8.0.45  
**Status**: ✅ Ready for Query Analytics Testing
