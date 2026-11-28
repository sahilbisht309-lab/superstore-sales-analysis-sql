USE superstore_project;  -- Selecting the project database and checking the total number of rows

SELECT COUNT(*) AS total_rows -- Counting the total number of rows in the raw table
 FROM orders_raw;  
SELECT *          -- the first five rows of the raw table
 FROM orders_raw LIMIT 5;
DESCRIBE orders_raw;  -- Checking the columns and data types in the raw table

-- Converting the order and ship date text into date values for checking
SELECT
    `Order Date` AS original_order_date,
    STR_TO_DATE(`Order Date`, '%c/%e/%Y') AS order_date,
    `Ship Date` AS original_ship_date,
    STR_TO_DATE(`Ship Date`, '%c/%e/%Y') AS ship_date
FROM orders_raw
LIMIT 5;


-- Summarizing total sales and profit by product category
SELECT
    `Category`,
    ROUND(SUM(`Sales`), 2) AS total_sales,
    ROUND(SUM(`Profit`), 2) AS total_profit
FROM orders_raw
GROUP BY `Category`
ORDER BY total_sales DESC;


-- Ranking regions by total profit
SELECT
    `Region`,
    ROUND(SUM(`Profit`), 2) AS total_profit
FROM orders_raw
GROUP BY `Region`
ORDER BY total_profit DESC;


-- Summarizing monthly sales and profit in date order
SELECT
    DATE_FORMAT(
        STR_TO_DATE(`Order Date`, '%c/%e/%Y'),
        '%Y-%m'
    ) AS order_month,
    ROUND(SUM(`Sales`), 2) AS total_sales,
    ROUND(SUM(`Profit`), 2) AS total_profit
FROM orders_raw
GROUP BY order_month
ORDER BY order_month;


-- top 10 products with teh heighest sales 
SELECT
    `Product Name`,
    ROUND(SUM(`Sales`), 2) AS total_sales,
    ROUND(SUM(`Profit`), 2) AS total_profit
FROM orders_raw
GROUP BY `Product Name`
ORDER BY total_sales DESC
LIMIT 10;


-- Comparing the  sales, profit, and average discount by customer segment
SELECT
    `Segment`,
    ROUND(SUM(`Sales`), 2) AS total_sales,
    ROUND(SUM(`Profit`), 2) AS total_profit,
    ROUND(AVG(`Discount`) * 100, 2) AS average_discount_percent
FROM orders_raw
GROUP BY `Segment`
ORDER BY total_sales DESC;


-- Checking whether any Row IDs appear more than once
SELECT COUNT(*) AS duplicate_row_id_count
FROM (
    SELECT `Row ID`
    FROM orders_raw
    GROUP BY `Row ID`
    HAVING COUNT(*) > 1
) AS duplicates;


-- Checking for missing values in key order, sales, and profit fields
SELECT
    SUM(CASE WHEN `Order ID` IS NULL OR TRIM(`Order ID`) = '' THEN 1 ELSE 0 END) AS missing_order_ids,
    SUM(CASE WHEN `Order Date` IS NULL OR TRIM(`Order Date`) = '' THEN 1 ELSE 0 END) AS missing_order_dates,
    SUM(CASE WHEN `Sales` IS NULL THEN 1 ELSE 0 END) AS missing_sales,
    SUM(CASE WHEN `Profit` IS NULL THEN 1 ELSE 0 END) AS missing_profit
FROM orders_raw;