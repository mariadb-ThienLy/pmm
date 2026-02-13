#!/bin/bash

echo "=== Generating Test Queries for Query Analytics ==="

# Function to run queries on a specific MySQL instance
run_queries() {
    local port=$1
    local instance_name=$2
    
    echo ""
    echo "=== Running queries on $instance_name (port $port) ==="
    
    # Simple SELECT queries
    mysql -h 127.0.0.1 -P $port -u root -proot_password test_db -e "SELECT * FROM users LIMIT 5;" 2>/dev/null
    mysql -h 127.0.0.1 -P $port -u root -proot_password test_db -e "SELECT * FROM orders LIMIT 5;" 2>/dev/null
    mysql -h 127.0.0.1 -P $port -u root -proot_password test_db -e "SELECT * FROM products LIMIT 5;" 2>/dev/null
    
    # Join query
    mysql -h 127.0.0.1 -P $port -u root -proot_password test_db -e "SELECT u.name, COUNT(o.id) as order_count FROM users u LEFT JOIN orders o ON u.id = o.user_id GROUP BY u.id;" 2>/dev/null
    
    # Aggregation query
    mysql -h 127.0.0.1 -P $port -u root -proot_password test_db -e "SELECT user_id, SUM(amount) as total_spent FROM orders GROUP BY user_id;" 2>/dev/null
    
    # Query with WHERE clause
    mysql -h 127.0.0.1 -P $port -u root -proot_password test_db -e "SELECT * FROM users WHERE email LIKE '%example.com';" 2>/dev/null
    
    # Slow query (will be captured in slow query log)
    mysql -h 127.0.0.1 -P $port -u root -proot_password test_db -e "SELECT SLEEP(0.5) FROM users;" 2>/dev/null
    
    # Complex query
    mysql -h 127.0.0.1 -P $port -u root -proot_password test_db -e "SELECT p.name, COUNT(o.id) as times_ordered FROM products p LEFT JOIN orders o ON p.id = o.id GROUP BY p.id ORDER BY times_ordered DESC;" 2>/dev/null
}

# Run queries on all three MySQL instances
run_queries 3311 "MySQL-1"
run_queries 3312 "MySQL-2"
run_queries 3313 "MySQL-3"

echo ""
echo "=== Test queries completed ==="
echo "Query Analytics should now show data in PMM Dashboard"
echo "Navigate to: http://localhost/graph/d/mysql-queries/mysql-queries"
