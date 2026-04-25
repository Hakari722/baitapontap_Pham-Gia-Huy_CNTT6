CREATE DATABASE mini_mart;
USE mini_mart;

CREATE TABLE customers (
    id INT PRIMARY KEY AUTO_INCREMENT,
    full_name VARCHAR(100) NOT NULL,
    phone VARCHAR(15) UNIQUE,
    address VARCHAR(255),
    customer_type ENUM('Normal', 'VIP') DEFAULT 'Normal'
);

CREATE TABLE products (
    id INT PRIMARY KEY AUTO_INCREMENT,
    product_name VARCHAR(100) NOT NULL,
    category VARCHAR(50),
    price DECIMAL(10,2) NOT NULL,
    stock INT DEFAULT 0 CHECK (stock >= 0)
);

CREATE TABLE orders (
    id INT PRIMARY KEY AUTO_INCREMENT,
    customer_id INT,
    order_date DATE,
    orders_status ENUM('completed', 'cancelled') DEFAULT 'completed',
    FOREIGN KEY (customer_id) REFERENCES customers(id)
);

CREATE TABLE order_details (
    id INT PRIMARY KEY AUTO_INCREMENT,
    order_id INT,
    product_id INT,
    quantity INT CHECK (quantity > 0),
    total_price DECIMAL(10,2),
    FOREIGN KEY (order_id) REFERENCES orders(id),
    FOREIGN KEY (product_id) REFERENCES products(id)
);

INSERT INTO customers (full_name, phone, address, customer_type) VALUES
('Nguyen Van A', '0901', 'Ha Noi', 'VIP'),
('Tran Thi B', '0902', 'Ha Noi', 'Normal'),
('Le Van C', '0903', 'HCM', 'VIP'),
('Pham Thi D', '0904', 'Da Nang', 'Normal'),
('Hoang Van E', '0905', 'Hai Phong', 'Normal'),
('Vu Thi F', '0906', 'Hue', 'Normal'),
('Do Van G', '0907', 'Ha Noi', 'Normal');

INSERT INTO products (product_name, category, price, stock) VALUES
('Coca Cola', 'Drink', 10000, 50),
('Pepsi', 'Drink', 9000, 40),
('Milk', 'Drink', 15000, 30),
('Bread', 'Food', 20000, 25),
('Cake', 'Food', 30000, 20),
('Noodles', 'Food', 5000, 100),
('Soap', 'Household', 12000, 60),
('Shampoo', 'Household', 50000, 15),
('Toothpaste', 'Household', 25000, 0), 
('Water', 'Drink', 8000, 70);

INSERT INTO orders (customer_id, order_date, orders_status) VALUES
(1, '2026-04-01', 'completed'),
(2, '2026-04-02', 'completed'),
(3, '2026-04-03', 'cancelled'),
(4, '2026-04-04', 'completed'),
(5, '2026-04-05', 'completed');

INSERT INTO order_details (order_id, product_id, quantity, total_price) VALUES
(1, 1, 2, 20000),
(1, 4, 1, 20000),
(2, 2, 3, 27000),
(2, 5, 1, 30000),
(3, 3, 2, 30000),
(3, 6, 5, 25000),
(4, 7, 2, 24000),
(4, 8, 1, 50000),
(4, 9, 1, 25000),
(5, 1, 3, 30000),
(5, 10, 2, 16000),
(5, 4, 1, 20000);

UPDATE products
SET stock = stock - 5
WHERE id = 1;

UPDATE products
SET stock = stock - 5
WHERE id = 1 AND stock >= 5;

SELECT id, product_name, category, price, stock
FROM products
WHERE category = 'Drink' AND price BETWEEN 10000 AND 50000 AND stock > 0;

SELECT 
    id,
    full_name,
    phone,
    address,
    customer_type
FROM customers
WHERE full_name LIKE 'Nguyen%' OR address = 'Ha Noi';

SELECT 
    o.id AS order_id,
    o.order_date,
    o.orders_status,
    c.full_name
FROM orders o
JOIN customers c ON o.customer_id = c.id
ORDER BY o.order_date DESC;

SELECT 
    c.full_name,
    o.order_date,
    p.product_name,
    od.quantity,
    p.price AS unit_price
FROM order_details od
JOIN orders o ON od.order_id = o.id
JOIN customers c ON o.customer_id = c.id
JOIN products p ON od.product_id = p.id;

SELECT 
    c.id,
    c.full_name,
    c.phone,
    c.address,
    c.customer_type
FROM customers c
LEFT JOIN orders o ON c.id = o.customer_id
WHERE o.id IS NULL;

SELECT 
    c.id,
    c.full_name,
    c.phone,
    c.address,
    c.customer_type
FROM customers c
WHERE NOT EXISTS (
    SELECT 1
    FROM orders o
    WHERE o.customer_id = c.id
);

SELECT 
    SUM(od.total_price) AS total_revenue
FROM orders o
JOIN order_details od ON o.id = od.order_id
WHERE o.orders_status = 'completed';

SELECT 
    category AS category_name,
    COUNT(id) AS total_products,
    AVG(price) AS avg_price
FROM products
GROUP BY category;

SELECT 
    c.full_name,
    SUM(od.total_price) AS total_spent
FROM customers c
JOIN orders o ON c.id = o.customer_id
JOIN order_details od ON o.id = od.order_id
WHERE o.orders_status = 'completed'
GROUP BY c.id, c.full_name
HAVING SUM(od.total_price) > 500000;

SELECT 
    id,
    product_name,
    category,
    price
FROM products
WHERE price > (
    SELECT AVG(price) FROM products
);