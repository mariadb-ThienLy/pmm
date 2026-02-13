# PMM Quick Start - 5 Minute Setup

## ✅ Everything is Already Running!

Your Percona Monitoring and Management (PMM) system is fully deployed and operational.

---

## Access PMM Right Now

### Open PMM Dashboard
```
URL: http://localhost
Username: admin
Password: admin
```

**Note**: If the page doesn't load immediately, wait 1-2 minutes for PMM to fully initialize.

---

## What You Have

### 3 MySQL Servers Running
- **MySQL-1**: Port 3311 (192.168.100.21)
- **MySQL-2**: Port 3312 (192.168.100.22)
- **MySQL-3**: Port 3313 (192.168.100.23)

All with:
- Root password: `root_password`
- PMM user: `pmm` / `pmm_password`
- Test database: `test_db` with sample data

### PMM Server
- Running latest Percona PMM
- Monitoring ready
- Query Analytics enabled

---

## Register MySQL with PMM (2 Steps)

### Step 1: Go to PMM Dashboard
1. Open http://localhost
2. Login: admin / admin

### Step 2: Add MySQL Services
1. Click **Configuration** → **Integrations** → **MySQL**
2. Click **Add Service**
3. For each MySQL instance:
   - **Service Name**: mysql-1 (or mysql-2, mysql-3)
   - **Hostname**: mysql-1 (or mysql-2, mysql-3)
   - **Port**: 3306
   - **Username**: pmm
   - **Password**: pmm_password

Done! Services will appear in **Inventory** → **Services**

---

## Generate Test Queries

Run this to populate Query Analytics:
```bash
bash /home/thien/workspace/pmm/scripts/generate-test-queries.sh
```

Then go to **Query Analytics** in PMM to see the queries.

---

## Useful Commands

### Check Status
```bash
docker-compose -f /home/thien/workspace/pmm/docker-compose.yml ps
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

### View Logs
```bash
docker logs pmm-server
docker logs mysql-1
```

### Stop Everything
```bash
docker-compose -f /home/thien/workspace/pmm/docker-compose.yml down
```

### Restart Everything
```bash
docker-compose -f /home/thien/workspace/pmm/docker-compose.yml restart
```

---

## Documentation

- **README.md** - Complete setup guide
- **SETUP_GUIDE.md** - Detailed instructions
- **DEPLOYMENT_SUMMARY.md** - Full reference

---

## That's It!

Your PMM system is ready. Start with registering the MySQL instances and running test queries.

**Happy monitoring! 🚀**
