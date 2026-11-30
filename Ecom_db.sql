CREATE DATABASE ECOM;
USE ECOM;

SHOW DATABASES;

-- 1. CUSTOMERS TABLE (10 Rows)
CREATE TABLE Customers (
    customer_id INT PRIMARY KEY,
    first_name VARCHAR(50),
    last_name VARCHAR(50),
    email VARCHAR(100),
    city VARCHAR(50),
    annual_income DECIMAL(10, 2)
);

INSERT INTO Customers (customer_id, first_name, last_name, email, city, annual_income) VALUES
(1, 'Aarav', 'Sharma', 'aarav.sharma@email.com', 'Mumbai', 120000.00),
(2, 'Ananya', 'Patel', 'ananya.p@email.com', 'Pune', 85000.00),
(3, 'Rohan', 'Verma', NULL, 'Mumbai', 60000.00),                 -- Edge case: NULL email (Q5)
(4, 'Sneha', 'Kulkarni', 'sneha.k@email.com', 'Delhi', 95000.00),
(5, 'Vikram', 'Singh', 'vikram.s@email.com', 'Bengaluru', 45000.00),
(6, 'Aditi', 'Joshi', NULL, 'Mumbai', 110000.00),                -- Edge case: Starts with 'A' + NULL email
(7, 'Kabir', 'Mehta', 'kabir.m@email.com', 'Pune', 72000.00),
(8, 'Neha', 'Desai', 'neha.d@email.com', 'Delhi', 55000.00),
(9, 'Arjun', 'Nair', 'arjun.n@email.com', 'Bengaluru', 150000.00), -- Edge case: Never placed an order (Q30)
(10, 'Pooja', 'Rao', 'pooja.r@email.com', 'Mumbai', 68000.00);     -- Edge case: Never placed an order (Q30)

-- 2. PRODUCTS TABLE (10 Rows)
CREATE TABLE Products (
    product_id INT PRIMARY KEY,
    product_name VARCHAR(100),
    category VARCHAR(50),
    unit_price DECIMAL(10, 2),
    cost_price DECIMAL(10, 2)
);

INSERT INTO Products (product_id, product_name, category, unit_price, cost_price) VALUES
(101, 'Apple Watch', 'Electronics', 68000.00, 50000.00),         -- Mentioned in doc notes (₹68,000)
(102, 'Sony Headphones', 'Electronics', 12000.00, 8000.00),
(103, 'Ergonomic Chair', 'Furniture', 15000.00, 10000.00),
(104, 'Study Desk', 'Furniture', 8500.00, 6000.00),
(105, 'Running Shoes', 'Apparel', 4500.00, 2500.00),
(106, 'Cotton Jacket', 'Apparel', 3200.00, 2000.00),
(107, 'Coffee Maker', 'Home Appliances', 5500.00, 3800.00),
(108, 'Air Fryer', 'Home Appliances', 7000.00, 5000.00),
(109, 'Smart Bulb', 'Electronics', 1200.00, 1200.00),            -- Edge case: Zero/Negative profit (Q50)
(110, 'Leather Backpack', 'Accessories', 4000.00, 2200.00);      -- Edge case: Never sold (Q42)

-- 3. ORDERS TABLE (12 Rows - Starts at 1101 as noted in instructions)
CREATE TABLE Orders (
    order_id INT PRIMARY KEY AUTO_INCREMENT,
    customer_id INT,
    order_date DATE,
    order_status VARCHAR(30),
    delivery_location VARCHAR(50),
    FOREIGN KEY (customer_id) REFERENCES Customers(customer_id)
) AUTO_INCREMENT = 1101;

INSERT INTO Orders (order_id, customer_id, order_date, order_status, delivery_location) VALUES
(1101, 1, '2026-09-02', 'Delivered', 'Mumbai'),
(1102, 2, '2026-09-05', 'Delivered', 'Pune'),
(1103, 1, '2026-09-08', 'Cancelled', 'Pune'),      -- Cust 1: Both Delivered & Cancelled (Q36) + Diff delivery location (Q58)
(1104, 3, '2026-09-10', 'Delivered', 'Mumbai'),
(1105, 4, '2026-09-12', 'Pending', 'Delhi'),
(1106, 5, '2026-09-15', 'Delivered', 'Bengaluru'),
(1107, 6, '2026-09-18', 'Shipped', 'Mumbai'),
(1108, 2, '2026-09-20', 'Delivered', 'Mumbai'),    -- Cust 2: Multiple orders + Diff delivery location (Q58)
(1109, 7, '2026-09-22', 'Cancelled', 'Pune'),      -- Cust 7: Only cancelled order (Q35, Q37)
(1110, 4, '2026-09-25', 'Delivered', 'Delhi'),
(1111, 8, '2026-10-02', 'Delivered', 'Delhi'),     -- Outside Sept 2026 (tests Q51 & Q74 MTD)
(1112, 1, '2026-10-05', 'Processing', 'Mumbai');   -- No payment record (Q66)

-- 4. SALES TABLE (14 Rows - Line items linking Orders & Products)
CREATE TABLE Sales (
    sale_id INT PRIMARY KEY AUTO_INCREMENT,
    order_id INT,
    product_id INT,
    quantity INT,
    sales_amount DECIMAL(10, 2),
    profit DECIMAL(10, 2),
    sale_date DATE,
    delivery_date DATE,
    FOREIGN KEY (order_id) REFERENCES Orders(order_id),
    FOREIGN KEY (product_id) REFERENCES Products(product_id)
);

INSERT INTO Sales (sale_id, order_id, product_id, quantity, sales_amount, profit, sale_date, delivery_date) VALUES
(1, 1101, 101, 2, 135000.00, 35000.00, '2026-09-02', '2026-09-04'), -- Matches doc note: Apple Watch sale ₹135,000 (2 units w/ ₹1k discount)
(2, 1101, 105, 1, 4500.00, 2000.00, '2026-09-02', '2026-09-04'),    -- Cust 1 buys across multiple categories (Q40)
(3, 1102, 103, 1, 15000.00, 5000.00, '2026-09-05', '2026-09-09'),   -- Delivery time = 4 days (> 3 days for Q55)
(4, 1103, 102, 1, 12000.00, 4000.00, '2026-09-08', NULL),           -- Cancelled order -> NULL delivery date (Q11)
(5, 1104, 104, 2, 17000.00, 5000.00, '2026-09-10', '2026-09-12'),
(6, 1105, 107, 1, 5500.00, 1700.00, '2026-09-12', NULL),            -- Pending order -> NULL delivery date (Q11, Q56)
(7, 1106, 106, 2, 6400.00, 2400.00, '2026-09-15', '2026-09-17'),
(8, 1106, 109, 3, 3300.00, -300.00, '2026-09-15', '2026-09-17'),    -- Negative profit sale (Q50)
(9, 1107, 108, 1, 7000.00, 2000.00, '2026-09-18', NULL),            -- Shipped, not yet delivered (Q56)
(10, 1108, 102, 2, 24000.00, 8000.00, '2026-09-20', '2026-09-25'),  -- Delivery time = 5 days (> 3 days for Q55)
(11, 1109, 105, 1, 4500.00, 2000.00, '2026-09-22', NULL),           -- Cancelled
(12, 1110, 101, 1, 68000.00, 18000.00, '2026-09-25', '2026-09-27'),
(13, 1111, 109, 2, 2400.00, 0.00, '2026-10-02', '2026-10-04'),      -- Zero profit sale (Q50)
(14, 1112, 105, 1, 4500.00, 2000.00, '2026-10-05', NULL);           -- Processing, no payment yet (Q66)

-- 5. PAYMENTS TABLE (11 Rows)
CREATE TABLE Payments (
    payment_id INT PRIMARY KEY AUTO_INCREMENT,
    order_id INT,
    payment_date DATE,
    payment_method VARCHAR(30),
    payment_status VARCHAR(30),
    payment_amount DECIMAL(10, 2),
    FOREIGN KEY (order_id) REFERENCES Orders(order_id)
);

INSERT INTO Payments (payment_id, order_id, payment_date, payment_method, payment_status, payment_amount) VALUES
(501, 1101, '2026-09-02', 'Credit Card', 'Completed', 139500.00),   -- Matches Order 1101 total (135000 + 4500)
(502, 1102, '2026-09-05', 'UPI', 'Completed', 15000.00),
(503, 1103, '2026-09-08', 'Credit Card', 'Refunded', 12000.00),    -- Refunded payment (Q63)
(504, 1104, '2026-09-10', 'Debit Card', 'Completed', 16500.00),     -- Edge case: Differs from Sales ₹17,000 (Q70)
(505, 1105, '2026-09-12', 'UPI', 'Pending', 5500.00),               -- Pending payment (Q62)
(506, 1106, '2026-09-15', 'Net Banking', 'Completed', 9700.00),     -- Matches Order 1106 total (6400 + 3300)
(507, 1107, '2026-09-18', 'UPI', 'Failed', 7000.00),                -- Failed payment (Q10, Q67)
(508, 1108, '2026-09-20', 'Credit Card', 'Completed', 24000.00),
(509, 1109, '2026-09-22', 'Debit Card', 'Failed', 4500.00),         -- Cust 7 has no successful payment (Q37)
(510, 1110, '2026-09-25', 'Credit Card', 'Completed', 68000.00),
(511, 1111, '2026-10-02', 'UPI', 'Completed', 2400.00);
-- Note: Order 1112 intentionally has NO row in Payments to satisfy Q66!

--  SQL ASSIGNMENT QUESTIOS

-- LEVEL 1: BASIC BUSINESS ANALYSIS

-- 1. Display all customer details.
SELECT * 
FROM Customers;

-- 2. Find the total number of customers registered in the database.
SELECT COUNT(*) AS total_customers 
FROM Customers;

-- 3. Find customers whose annual income is greater than ₹75,000.
SELECT * 
FROM Customers 
WHERE annual_income > 75000;

-- 4. Display customers whose first name starts with the letter 'A'. 
SELECT * 
FROM Customers 
WHERE first_name LIKE 'A%';

-- 5. Find customers whose email address is missing.
SELECT * 
FROM Customers 
WHERE email IS NULL;

-- 6. Display all distinct product categories.
SELECT DISTINCT category 
FROM Products;

-- 7. Find products with a unit price greater than ₹5,000.

SELECT *
FROM PRODUCTS
WHERE unit_price > 5000;

-- 8. Display the five most expensive products.
SELECT *
FROM PRODUCTS
ORDER BY unit_price DESC LIMIT 5;

-- 9. Find all orders with the status 'Delivered'.
SELECT *
FROM ORDERS
WHERE ORDER_STATUS = 'DELIVERED';

-- 10. Display all payments with the status 'Failed'.
SELECT *
FROM PAYMENTS
WHERE PAYMENT_STATUS = 'FAILED';

-- 11. Find sales records where the delivery date is `NULL`.
SELECT *
FROM SALES
WHERE DELIVERY_DATE IS NULL;

-- 12. Display all orders placed for customers from Mumbai.
SELECT * 
FROM ORDERS
WHERE CUSTOMER_ID IN (
    SELECT CUSTOMER_ID 
    FROM CUSTOMERS 
    WHERE CITY = 'Mumbai'
);                             -- CAN ALSO BE DONE USING JOINTS

-- USING JOINTS

SELECT *
FROM ORDERS O
JOIN CUSTOMERS C
ON O.CUSTOMER_ID = C.CUSTOMER_ID
WHERE CITY = 'Mumbai';

-- ## Level 2: Sales and revenue analysis
-- Focus: `SUM()`, `AVG()`, `COUNT()`, `MIN()`, `MAX()`, `GROUP BY`, `HAVING`.

-- 13\. Calculate the total revenue generated by the business.

SELECT SUM(SALES_AMOUNT) AS TOTAL_REVENUE
FROM SALES;

-- 14\. Calculate the total profit generated by the business.

SELECT SUM(PROFIT) AS TOTAL_PROFIT
FROM SALES;

-- 15\. Find the average sales amount per sales transaction.

SELECT AVG(SALES_AMOUNT) AS AVERAGE_SALES_AMOUNT
FROM SALES;

-- 16\. Calculate the total quantity of products sold.

SELECT SUM(QUANTITY) AS TOTAL_QUANTITY
FROM SALES;

-- 17\. Find the highest and lowest sales amounts.

SELECT
MAX(SALES_AMOUNT) AS HIGHEST_SALES_AMOUNT,
MIN(SALES_AMOUNT) AS LOWEST_SALES_AMOUNT
FROM SALES;

-- 18\. Calculate total revenue generated by each product.

SELECT PRODUCT_ID, SUM(SALES_AMOUNT) AS TOTAL_REVENUE
FROM SALES
GROUP BY PRODUCT_ID;

-- 18. WITH JOINTS

SELECT
P.PRODUCT_ID,
P.PRODUCT_NAME,
SUM(SALES_AMOUNT) AS TOTAL_REVENUE
FROM PRODUCTS P
JOIN SALES S
ON P.PRODUCT_ID = S.PRODUCT_ID
GROUP BY P.PRODUCT_ID, P.PRODUCT_NAME;

-- 19\. Find total sales generated by each product category.

SELECT P.CATEGORY,
SUM(SALES_AMOUNT) AS TOTAL_SALES
FROM PRODUCTS P
JOIN SALES S
ON P.PRODUCT_ID = S.PRODUCT_ID
GROUP BY P.CATEGORY;

-- 20\. Identify the product category generating the highest revenue.

SELECT P.CATEGORY,
SUM(SALES_AMOUNT) AS TOTAL_REVENUE
FROM PRODUCTS P
JOIN SALES S
ON P.PRODUCT_ID = S.PRODUCT_ID
GROUP BY CATEGORY
ORDER BY TOTAL_REVENUE DESC LIMIT 1;

-- 21\. Find total revenue generated by each location.

SELECT 
O.DELIVERY_LOCATION, 
SUM(SALES_AMOUNT) AS TOTAL_REVENUE
FROM ORDERS O
JOIN SALES S 
ON O.ORDER_ID = S.ORDER_ID
GROUP BY O.DELIVERY_LOCATION;

-- 22\. Calculate total profit generated by each location.

SELECT 
O.DELIVERY_LOCATION, 
SUM(PROFIT) AS TOTAL_PROFIT
FROM ORDERS O
JOIN SALES S 
ON O.ORDER_ID = S.ORDER_ID
GROUP BY O.DELIVERY_LOCATION;

-- 23\. Find the number of orders in each order status.

SELECT ORDER_STATUS, COUNT(ORDER_ID) AS ORDER_COUNT
FROM ORDERS
GROUP BY ORDER_STATUS;

-- 24\. Find the average annual income of customers.

SELECT AVG(ANNUAL_INCOME) AS AVERAGE_ANNUAL_INCOME
FROM CUSTOMERS;

-- 25\. Identify products that have generated total sales greater than ₹10,000.

SELECT PRODUCT_ID, SUM(SALES_AMOUNT) AS TOTAL_SALES
FROM SALES
GROUP BY PRODUCT_ID
HAVING SUM(SALES_AMOUNT) > 10000;

-- WITH JOINTS

SELECT
P.PRODUCT_ID,
P.PRODUCT_NAME,
SUM(SALES_AMOUNT) AS TOTAL_SALES
FROM PRODUCTS P 
JOIN SALES S 
ON P.PRODUCT_ID = S.PRODUCT_ID
GROUP BY P.PRODUCT_ID, P.PRODUCT_NAME
HAVING SUM(SALES_AMOUNT) > 10000;

-- 26\. Find customers whose total sales exceed ₹5,000.

SELECT 
    O.CUSTOMER_ID,
    SUM((SELECT SUM(S.SALES_AMOUNT) 
    FROM SALES S 
    WHERE S.ORDER_ID = O.ORDER_ID)) AS TOTAL_SALES
FROM ORDERS O
GROUP BY O.CUSTOMER_ID
HAVING TOTAL_SALES > 5000;

-- WITH JOINTS

SELECT 
    O.CUSTOMER_ID, 
    SUM(S.SALES_AMOUNT) AS TOTAL_SALES
FROM ORDERS O
JOIN SALES S ON O.ORDER_ID = S.ORDER_ID
GROUP BY O.CUSTOMER_ID
HAVING SUM(S.SALES_AMOUNT) > 5000;

-- 27\. Identify locations where total revenue exceeds ₹10,000.

SELECT 
    O.DELIVERY_LOCATION, 
    SUM(S.SALES_AMOUNT) AS TOTAL_REVENUE
FROM ORDERS O
JOIN SALES S ON O.ORDER_ID = S.ORDER_ID
GROUP BY O.DELIVERY_LOCATION
HAVING SUM(S.SALES_AMOUNT) > 10000;

## Level 3: Customer behavior analysis

-- Focus: `GROUP BY`, joins, subqueries, aggregate functions.

-- 28\. Display each customer's full name and annual income.

SELECT CONCAT(FIRST_NAME, ' ', LAST_NAME) AS FULL_NAME, ANNUAL_INCOME
FROM CUSTOMERS;

-- 29\. Find customers who have placed more than one order.

SELECT 
    C.CUSTOMER_ID, 
    CONCAT(C.FIRST_NAME, ' ', C.LAST_NAME) AS FULL_NAME, 
    COUNT(O.ORDER_ID) AS TOTAL_ORDERS
FROM CUSTOMERS C
JOIN ORDERS O ON C.CUSTOMER_ID = O.CUSTOMER_ID
GROUP BY C.CUSTOMER_ID, C.FIRST_NAME, C.LAST_NAME
HAVING COUNT(O.ORDER_ID) > 1;

-- 30\. Identify customers who have never placed an order.



-- 31\. Find customers who have made purchases worth more than ₹10,000 in total.

-- 32\. Identify the customer who generated the highest total revenue.

-- 33\. Find the number of orders placed by each customer.

-- 34\. Calculate the average order value for each customer.

-- 35\. Identify customers who have cancelled orders.

-- 36\. Find customers who have both delivered and cancelled orders.

-- 37\. Identify customers who have not made any successful payments.

-- 38\. Find customers with annual income greater than the average annual income of all customers.

-- 39\. Identify the top three customers based on total sales.

-- 40\. Find customers who purchased products from more than one category.


