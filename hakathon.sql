CREATE DATABASE Hakathon_01_de04;
USE Hakathon_01_de04;

DROP TABLE IF EXISTS Payment;
DROP TABLE IF EXISTS Orders;
DROP TABLE IF EXISTS Product;
DROP TABLE IF EXISTS Customer;
-- PHẦN 1: Tạo CSDL và các bảng:
-- 1/ Tạo bảng

-- Bảng Customer
CREATE TABLE Customer(
	customer_id VARCHAR(5) PRIMARY KEY NOT NULL,
    customer_name VARCHAR(100) NOT NULL,
    customer_email VARCHAR(100) NOT NULL UNIQUE,
    customer_phone VARCHAR(15) NOT NULL UNIQUE,
    customer_address VARCHAR(255) NOT NULL
);

-- Bảng Product
CREATE TABLE Product(
	product_id VARCHAR(5) PRIMARY KEY NOT NULL ,
    product_name VARCHAR(50) NOT NULL,
    product_price DECIMAL(10, 2) NOT NULL,
    category VARCHAR(20) NOT NULL,
    stock_quantity INT NOT NULL
);

-- Bảng Order
CREATE TABLE Orders(
	order_id INT PRIMARY KEY NOT NULL AUTO_INCREMENT,
    customer_id	VARCHAR(5) NOT NULL,
    product_id	VARCHAR(5) NOT NULL,
    order_date	DATE NOT NULL,
    order_quantity	INT	NOT NULL,
    total_amount	DECIMAL(10, 2) NOT NULL,
    
    CONSTRAINT fk_orders_customer FOREIGN KEY (customer_id) REFERENCES Customer(customer_id),
    CONSTRAINT fk_orders_product FOREIGN KEY (product_id) REFERENCES Product(product_id)
);

-- Bảng Payment
CREATE TABLE Payment(
	payment_id	INT PRIMARY KEY NOT NULL AUTO_INCREMENT,
    order_id INT NOT NULL,
    payment_method	VARCHAR(50) NOT NULL,
    payment_date	DATE NOT NULL,
    payment_status	VARCHAR(50) NOT NULL,
    
    CONSTRAINT fk_payment_order FOREIGN KEY (order_id) REFERENCES Orders(order_id)
);

-- 2/ Chèn dữ liệu

-- Customer
-- INSERT INTO Customer (customer_id, customer_full_name, customer_email, customer_phone, customer_address) VALUES
INSERT INTO Customer (customer_id, customer_name, customer_email, customer_phone, customer_address) VALUES
('C001', 'Nguyen Anh Tu', 'tu.nguyen@example.com', '0987654321', 'Hanoi'),
('C002', 'Tran Thi Mai', 'mai.tran@example.com', '0987654322', 'Ho Chi Minh'),
('C003', 'Le Minh Hoang', 'hoang.le@example.com', '0987654323', 'Danang'),
('C004', 'Pham Hoang Nam', 'nam.pham@example.com', '0987654324', 'Hue'),
('C005', 'Vu Minh Thu', 'thu.vu@example.com', '0987654325', 'Hai Phong');

-- Product
INSERT INTO Product(product_id, product_name, category, product_price, stock_quantity) VALUES
('P001', 'Laptop Dell', 'Electronics', '15000.00', '10'),
('P002', 'iPhone 15', 'Electronics', '20000.00', '5'),
('P003', 'T-Shirt', 'Clothing', '200.00', '50'),
('P004', 'Running Shoes', 'Footwear', '1500.00', '20'),
('P005', 'Table Lamp', 'Furniture', '500.00', '15');

-- Orders
INSERT INTO Orders (order_id, customer_id, product_id, order_date, order_quantity, total_amount) VALUES
(1, 'C001', 'P001', '2025-06-01', 1, 15000.00),
(2, 'C002', 'P003', '2025-06-02', 2, 400.00),
(3, 'C003', 'P002', '2025-06-03', 1, 20000.00),
(4, 'C001', 'P004', '2025-06-03', 1, 1500.00),
(5, 'C005', 'P001', '2025-06-04', 2, 30000.00);

-- Payment
INSERT INTO Payment(payment_id, order_id, payment_date, payment_method, payment_status) VALUES
(1, 1, '2025-06-01', 'Banking', 'Paid'),
(2, 2, '2025-06-02', 'Cash', 'Paid'),
(3, 3, '2025-06-03', 'Credit Card', 'Paid'),
(4, 4, '2025-06-04', 'Banking', 'Pending'),
(5, 5, '2025-06-05', 'Credit Card', 'Paid');

-- PHẦN 2: Truy vấn dữ liệu cơ bản
-- 3/
UPDATE Customer
SET customer_phone = '0999888777'
WHERE customer_id = 'C001';

-- 4/
UPDATE Product
SET stock_quantity = stock_quantity + 50,
	product_price = product_price * 1.1
WHERE product_id = 'P003';

-- 5/
SET SQL_SAFE_UPDATES = 0;
DELETE FROM Payment
WHERE payment_status = 'Pending' AND payment_method = 'Banking';
SET SQL_SAFE_UPDATES = 1;

-- 6/
SELECT product_id, product_name, product_price
FROM Product
WHERE category = 'Electronics' AND product_price > 10000;

-- 7/
SELECT customer_name AS customer_name, customer_email, customer_address
FROM Customer
WHERE customer_name LIKE 'Nguyen %';

-- 8
SELECT order_id, order_date, total_amount
FROM Orders
ORDER BY total_amount DESC;

-- 9
-- SELECT payment_id, order_id, payment_date, payment_method, payment_status
-- FROM Payment
-- ORDER BY payment_date DESC
-- LIMIT 3;

SELECT *
FROM Payment
ORDER BY payment_date DESC
LIMIT 3;

-- 10
SELECT product_id, product_name
FROM Product
ORDER BY product_id
LIMIT 2, 3;


-- PHẦN 3: Truy vấn dữ liệu nâng cao

-- 11/ Orders với amount > 1000
SELECT o.order_id, c.customer_name AS customer_name, p.product_name, o.total_amount 
FROM Orders o
JOIN Customer c ON o.customer_id = c.customer_id
JOIN Product p ON o.product_id = p.product_id
WHERE o.total_amount > 1000;

-- 12/ tất cả các sản phẩm trong hệ thống, bao gồm cả những sản phẩm chưa từng được đặt hàng
SELECT p.product_id, p.product_name, o.order_id
FROM Product p
LEFT JOIN Orders o ON p.product_id = o.product_id
ORDER BY p.product_id, o.order_id;

-- 13/ tổng danh thu cho từng loại sản phẩm. Kết quả hiển thị 2 cột: category và Total_Revenue
SELECT p.category, SUM(o.total_amount) AS Total_Revenue
FROM Orders o
JOIN Product p ON o.product_id = p.product_id
GROUP BY p.category;

-- 14/ số lượng đơn hàng của mỗi khách hàng + những khách hàng đã đặt từ 2 đơn trở lên
SELECT c.customer_name AS customer_name, COUNT(o.order_id) AS Order_Count
FROM Customer c
JOIN Orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.customer_name
HAVING COUNT(o.order_id) >= 2;
-- HAVING Order_Count >= 2;

-- 15/ thông tin chi tiết các đơn hàng. 
	-- có giá trị đơn hàng cao hơn giá trị trung bình của tất cả các đơn hàng trong bảng Order
SELECT o.order_id, c.customer_name AS customer_name, o.total_amount
FROM Orders o
JOIN Customer c ON o.customer_id = c.customer_id
WHERE o.total_amount > (SELECT AVG(total_amount) FROM Orders);

-- 16/ những khách hàng đã từng mua sản phẩm có danh mục là 'Electronics'
SELECT DISTINCT c.customer_name AS customer_name, c.customer_phone
FROM Customer c
JOIN Orders o ON c.customer_id = o.customer_id
JOIN Product p ON o.product_id = p.product_id
WHERE p.category = 'Electronics';

-- 17/ thông tin tổng hợp gồm: order_id, customer_name, product_name, payment_method và payment_status
SELECT o.order_id, c.customer_name AS customer_name, p.product_name,
	   pay.payment_method, pay.payment_status
FROM Orders o
JOIN Customer c ON o.customer_id = c.customer_id
JOIN Product p ON o.product_id = p.product_id
LEFT JOIN Payment pay ON o.order_id = pay.order_id;
