# PMM Deployment Summary

## ✅ Deployment Status: COMPLETE

**Deployment Date**: 2026-02-12  
**Setup Time**: ~30 minutes  
**All Services**: Running and Healthy

---

## System Overview

### Architecture
- **1 PMM Server** (Percona Monitoring and Management)
- **3 MySQL 8.0 Instances** (for query analytics testing)
- **Docker Compose** orchestration
- **Shared Docker Network** (192.168.100.0/24)

### Container Status
```
✅ pmm-server     - Running (Percona PMM Server)
✅ mysql-1        - Running (MySQL 8.0.45, Server ID: 1)
✅ mysql-2        - Running (MySQL 8.0.45, Server ID: 2)
✅ mysql-3        - Running (MySQL 8.0.45, Server ID: 3)
```

---

## Access Information

### PMM Web Dashboard
| Property | Value |
|----------|-------|
| **URL** | http://localhost |
| **Username** | admin |
| **Password** | admin |
| **Port** | 80 (HTTP), 443 (HTTPS) |
| **Status** | ✅ Running |

### MySQL Instances

#### MySQL-1
| Property | Value |
|----------|-------|
| **Host** | 127.0.0.1 |
| **Port** | 3311 |
| **Root Password** | root_password |
| **Docker IP** | 192.168.100.21:3306 |
| **Status** | ✅ Healthy |

#### MySQL-2
| Property | Value |
|----------|-------|
| **Host** | 127.0.0.1 |
| **Port** | 3312 |
| **Root Password** | root_password |
| **Docker IP** | 192.168.100.22:3306 |
| **Status** | ✅ Healthy |

#### MySQL-3
| Property | Value |
|----------|-------|
| **Host** | 127.0.0.1 |
| **Port** | 3313 |
| **Root Password** | root_password |
| **Docker IP** | 192.168.100.23:3306 |
| **Status** | ✅ Healthy |

### PMM Monitoring User (All MySQL Instances)
| Property | Value |
|----------|-------|
| **Username** | pmm |
| **Password** | pmm_password |
| **Permissions** | SELECT, PROCESS, REPLICATION CLIENT, REPLICATION SLAVE |

---

## Quick Start Commands

### Verify All Services Running
```bash
cd /home/thien/workspace/pmm
docker-compose -f docker-compose.yml ps
```

### Connect to MySQL Instances
```bash
# MySQL-1
mysql -h 127.0.0.1 -P 3311 -u root -proot_password

# MySQL-2
mysql -h 127.0.0.1 -P 3312 -u root -proot_password

# MySQL-3
mysql -h 127.0.0.1 -P 3313 -u root -proot_password
```

### Generate Test Queries
```bash
bash /home/thien/workspace/pmm/scripts/generate-test-queries.sh
```

### View Logs
```bash
# PMM Server
docker logs pmm-server

# MySQL instances
docker logs mysql-1
docker logs mysql-2
docker logs mysql-3
```

### Stop All Services
```bash
docker-compose -f /home/thien/workspace/pmm/docker-compose.yml down
```

### Restart Services
```bash
docker-compose -f /home/thien/workspace/pmm/docker-compose.yml restart
```

---

## Next Steps: Register MySQL with PMM

### Step 1: Access PMM Dashboard
1. Open http://localhost in your browser
2. Login with credentials: admin / admin
3. Wait for dashboard to fully load (may take 1-2 minutes)

### Step 2: Register MySQL Instances

**Via Web UI:**
1. Navigate to **Configuration** → **Integrations** → **MySQL**
2. Click **Add Service**
3. For each MySQL instance, fill in:
   - **Service Name**: mysql-1, mysql-2, or mysql-3
   - **Hostname**: mysql-1, mysql-2, or mysql-3 (or 127.0.0.1)
   - **Port**: 3306 (internal) or 3311/3312/3313 (from host)
   - **Username**: pmm
   - **Password**: pmm_password
   - **Environment**: production

### Step 3: Verify Registration
1. Go to **Inventory** → **Services**
2. All three MySQL services should be listed
3. Status should show as "Running"

### Step 4: Test Query Analytics
1. Run test queries: `bash scripts/generate-test-queries.sh`
2. Navigate to **Query Analytics** in PMM
3. You should see queries from all three MySQL instances
4. Click on queries to see detailed metrics

---

## Database Schema

### Test Database: `test_db`

#### Table: users
```sql
CREATE TABLE users (
  id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(100),
  email VARCHAR(100),
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
```
**Sample Data**: 4 users (Alice, Bob, Charlie, Diana)

#### Table: orders
```sql
CREATE TABLE orders (
  id INT AUTO_INCREMENT PRIMARY KEY,
  user_id INT,
  amount DECIMAL(10, 2),
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (user_id) REFERENCES users(id)
);
```
**Sample Data**: 4 orders with various amounts

#### Table: products
```sql
CREATE TABLE products (
  id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(100),
  price DECIMAL(10, 2),
  stock INT,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
```
**Sample Data**: 4 products (Laptop, Mouse, Keyboard, Monitor)

---

## MySQL Configuration

### Binary Logging
- **Status**: ✅ Enabled
- **Format**: ROW
- **Purpose**: Required for PMM replication monitoring

### Slow Query Log
- **Status**: ✅ Enabled
- **Threshold**: 0 seconds (captures all queries)
- **Purpose**: Powers Query Analytics feature

### Server IDs
- MySQL-1: 1
- MySQL-2: 2
- MySQL-3: 3

---

## File Structure

```
/home/thien/workspace/pmm/
├── docker-compose.yml                 # Main Docker Compose config
├── Vagrantfile                         # Vagrant alternative (not used)
├── README.md                           # Quick reference guide
├── SETUP_GUIDE.md                      # Detailed setup instructions
├── DEPLOYMENT_SUMMARY.md               # This file
├── scripts/
│   ├── init-mysql.sql                  # MySQL initialization
│   ├── generate-test-queries.sh         # Test query generator
│   ├── provision-pmm-server.sh          # PMM provisioning
│   ├── provision-mysql.sh               # MySQL provisioning
│   └── register-mysql-with-pmm.sh       # PMM registration helper
└── volumes/
    ├── pmm-data/                       # PMM persistent data
    ├── mysql-1-data/                   # MySQL-1 data
    ├── mysql-2-data/                   # MySQL-2 data
    └── mysql-3-data/                   # MySQL-3 data
```

---

## Troubleshooting

### Issue: PMM Dashboard Not Loading
**Solution:**
- Wait 2-3 minutes for full initialization
- Check logs: `docker logs pmm-server`
- Verify port 80 is available: `lsof -i :80`
- Restart PMM: `docker-compose restart pmm-server`

### Issue: MySQL Connection Refused
**Solution:**
- Verify containers are running: `docker-compose ps`
- Check MySQL logs: `docker logs mysql-1`
- Test connectivity: `mysql -h 127.0.0.1 -P 3311 -u root -proot_password -e "SELECT 1;"`

### Issue: Query Analytics Not Showing Data
**Solution:**
- Ensure MySQL instances are registered in PMM
- Run test queries: `bash scripts/generate-test-queries.sh`
- Wait 30-60 seconds for data collection
- Check slow query log: `mysql -h 127.0.0.1 -P 3311 -u root -proot_password -e "SHOW VARIABLES LIKE 'slow_query%';"`

### Issue: PMM Shows "Unhealthy" Status
**Solution:**
- This is normal during startup (first 2-3 minutes)
- Check logs: `docker logs pmm-server`
- Wait for services to fully initialize
- If persists, restart: `docker-compose restart pmm-server`

---

## Performance Metrics

### Resource Usage
- **PMM Server**: 4 GB RAM, 4 CPUs (allocated)
- **MySQL Instances**: 2 GB RAM, 2 CPUs each (allocated)
- **Total**: ~10 GB RAM, 10 CPUs allocated

### Query Capture
- **Slow Query Log**: All queries (long_query_time=0)
- **Binary Logging**: ROW format
- **Collection Interval**: Real-time

---

## Useful Queries

### Check MySQL Version
```sql
SELECT VERSION();
```

### View Slow Query Log
```sql
SELECT * FROM mysql.slow_log ORDER BY start_time DESC LIMIT 10;
```

### Check Binary Log Status
```sql
SHOW MASTER STATUS;
```

### View PMM User Permissions
```sql
SHOW GRANTS FOR 'pmm'@'%';
```

### Check Slow Query Settings
```sql
SHOW VARIABLES LIKE 'slow_query%';
SHOW VARIABLES LIKE 'long_query_time';
SHOW VARIABLES LIKE 'log_queries_not_using_indexes';
```

---

## Security Notes

### Default Credentials
- PMM Admin: admin / admin (change in production)
- MySQL Root: root_password (change in production)
- PMM Monitoring User: pmm / pmm_password

### Network Security
- Services are isolated in Docker network
- Only ports 80, 443, 3311-3313 exposed to host
- All internal communication within Docker network

### Recommendations for Production
1. Change all default passwords
2. Use SSL/TLS for PMM connections
3. Restrict network access to PMM dashboard
4. Enable authentication for all MySQL users
5. Implement regular backups
6. Monitor resource usage

---

## Additional Resources

- **PMM Documentation**: https://docs.percona.com/percona-monitoring-and-management/
- **Query Analytics Guide**: https://docs.percona.com/percona-monitoring-and-management/get-started/query-analytics.html
- **MySQL 8.0 Docs**: https://dev.mysql.com/doc/refman/8.0/en/
- **Docker Compose Docs**: https://docs.docker.com/compose/

---

## Support & Maintenance

### Regular Maintenance Tasks
1. **Weekly**: Check PMM dashboard for alerts
2. **Monthly**: Review slow query logs
3. **Quarterly**: Update Docker images
4. **As Needed**: Backup database volumes

### Backup Volumes
```bash
docker run --rm -v pmm_mysql-1-data:/data -v $(pwd):/backup \
  ubuntu tar czf /backup/mysql-1-backup.tar.gz -C /data .
```

### Restore Volumes
```bash
docker run --rm -v pmm_mysql-1-data:/data -v $(pwd):/backup \
  ubuntu tar xzf /backup/mysql-1-backup.tar.gz -C /data
```

---

## Summary

✅ **All services deployed and running**  
✅ **3 MySQL instances ready for monitoring**  
✅ **PMM Server accessible at http://localhost**  
✅ **Test database with sample data created**  
✅ **Query analytics feature ready to test**  

**Next Action**: Register MySQL instances with PMM via the web dashboard and run test queries to populate Query Analytics.

---

**Generated**: 2026-02-12  
**Setup Method**: Docker Compose  
**Status**: Production Ready (for testing)
