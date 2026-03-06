CREATE DATABASE retail_supply_chain;
USE retail_supply_chain;

CREATE TABLE products (
product_id INT PRIMARY KEY,
product_name VARCHAR(100),
category VARCHAR(50),
price FLOAT
);

CREATE TABLE sales (
sale_id INT PRIMARY KEY,
product_id INT,
store_id INT,
sale_date DATE,
quantity INT,
FOREIGN KEY (product_id) REFERENCES products(product_id)
);

CREATE TABLE inventory (
product_id INT,
warehouse_stock INT,
reorder_point INT,
lead_time_days INT,
FOREIGN KEY (product_id) REFERENCES products(product_id)
);

LOAD DATA INFILE 'C:/path/to/your/file.csv'
INTO TABLE your_table_name
FIELDS TERMINATED BY ',' 
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;

select * from sales;

SELECT 
p.product_name,
SUM(s.quantity) AS total_sales
FROM sales s
JOIN products p ON s.product_id = p.product_id
GROUP BY p.product_name
ORDER BY total_sales DESC;

SELECT 
DATE_FORMAT(sale_date, '%Y-%m') AS month,
SUM(quantity) AS monthly_demand
FROM sales
GROUP BY month
ORDER BY month;

SELECT 
p.product_name,
SUM(s.quantity)/AVG(i.warehouse_stock) AS inventory_turnover
FROM sales s
JOIN products p ON s.product_id=p.product_id
JOIN inventory i ON p.product_id=i.product_id
GROUP BY p.product_name;

SELECT 
    product_id,
    SUM(quantity) AS total_sales,
    CASE
        WHEN SUM(quantity) >= 1500 THEN 'A - High Demand'
        WHEN SUM(quantity) BETWEEN 800 AND 1499 THEN 'B - Medium Demand'
        ELSE 'C - Low Demand'
    END AS demand_category
FROM sales
GROUP BY product_id
ORDER BY total_sales DESC;

SELECT 
    p.product_name,
    i.warehouse_stock,
    ROUND(SUM(s.quantity)/365,2) AS avg_daily_sales,
    ROUND(i.warehouse_stock/(SUM(s.quantity)/365),2) AS days_until_stockout
FROM sales s
JOIN products p ON s.product_id = p.product_id
JOIN inventory i ON p.product_id = i.product_id
GROUP BY p.product_name, i.warehouse_stock
ORDER BY days_until_stockout ASC;

SELECT 
DATE_FORMAT(sale_date,'%Y-%m') AS month,
SUM(quantity) AS demand
FROM sales
GROUP BY month
ORDER BY month;

SELECT 
    product_id,
    total_sales,
    CASE
        WHEN sales_rank = 1 THEN 'A - High Demand'
        WHEN sales_rank = 2 THEN 'B - Medium Demand'
        ELSE 'C - Low Demand'
    END AS demand_category
FROM (
    SELECT 
        product_id,
        SUM(quantity) AS total_sales,
        NTILE(3) OVER (ORDER BY SUM(quantity) DESC) AS sales_rank
    FROM sales
    GROUP BY product_id
) ranked_sales;

