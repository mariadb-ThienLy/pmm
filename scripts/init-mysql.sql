-- Create PMM monitoring user
CREATE USER IF NOT EXISTS 'pmm'@'%' IDENTIFIED BY 'pmm_password';
GRANT SELECT, PROCESS, REPLICATION CLIENT, REPLICATION SLAVE ON *.* TO 'pmm'@'%';
GRANT SELECT ON performance_schema.* TO 'pmm'@'%';
GRANT SELECT ON mysql.* TO 'pmm'@'%';
FLUSH PRIVILEGES;

-- Create test database and tables for query analytics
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
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (user_id) REFERENCES users(id)
);

CREATE TABLE IF NOT EXISTS products (
  id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(100),
  price DECIMAL(10, 2),
  stock INT,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Insert sample data
INSERT INTO users (name, email) VALUES ('Alice Johnson', 'alice@example.com');
INSERT INTO users (name, email) VALUES ('Bob Smith', 'bob@example.com');
INSERT INTO users (name, email) VALUES ('Charlie Brown', 'charlie@example.com');
INSERT INTO users (name, email) VALUES ('Diana Prince', 'diana@example.com');

INSERT INTO products (name, price, stock) VALUES ('Laptop', 999.99, 10);
INSERT INTO products (name, price, stock) VALUES ('Mouse', 29.99, 50);
INSERT INTO products (name, price, stock) VALUES ('Keyboard', 79.99, 30);
INSERT INTO products (name, price, stock) VALUES ('Monitor', 299.99, 15);

INSERT INTO orders (user_id, amount) VALUES (1, 1099.98);
INSERT INTO orders (user_id, amount) VALUES (2, 109.98);
INSERT INTO orders (user_id, amount) VALUES (3, 379.98);
INSERT INTO orders (user_id, amount) VALUES (4, 999.99);
