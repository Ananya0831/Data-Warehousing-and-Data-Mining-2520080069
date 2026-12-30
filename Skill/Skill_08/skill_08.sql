-- Calculate total sales
SELECT SUM(total_amount) AS total_sales
FROM sales;

-- Calculate average sales
SELECT AVG(total_amount) AS average_sales
FROM sales;

-- Find maximum sales
SELECT MAX(total_amount) AS maximum_sales
FROM sales;

-- Find minimum sales
SELECT MIN(total_amount) AS minimum_sales
FROM sales;

-- Count total transactions
SELECT COUNT(*) AS total_transactions
FROM sales;

-- Calculate total sales for each product
SELECT
    p.product_name,
    SUM(s.total_amount) AS total_sales
FROM sales s
JOIN product p ON s.product_id = p.product_id
GROUP BY p.product_name;

-- Calculate total sales for each region
SELECT
    st.region,
    SUM(s.total_amount) AS total_sales
FROM sales s
JOIN store st ON s.store_id = st.store_id
GROUP BY st.region;

-- Calculate total sales for each year
SELECT
    dd.year,
    SUM(s.total_amount) AS total_sales
FROM sales s
JOIN date_dimension dd ON s.date_id = dd.date_id
GROUP BY dd.year;

-- Calculate city-wise, region-wise and grand total sales
SELECT
    st.region,
    st.city,
    SUM(s.total_amount) AS total_sales
FROM sales s
JOIN store st ON s.store_id = st.store_id
GROUP BY ROLLUP(st.region, st.city);

-- Calculate sales totals across all combinations of region and product category
SELECT
    st.region,
    p.category,
    SUM(s.total_amount) AS total_sales
FROM sales s
JOIN store st ON s.store_id = st.store_id
JOIN product p ON s.product_id = p.product_id
GROUP BY CUBE(st.region, p.category);

-- Calculate sales using different grouping combinations
SELECT
    st.region,
    p.category,
    SUM(s.total_amount) AS total_sales
FROM sales s
JOIN store st ON s.store_id = st.store_id
JOIN product p ON s.product_id = p.product_id
GROUP BY GROUPING SETS
(
    (st.region),
    (p.category),
    (st.region, p.category),
    ()
);


-- Create an index on product_id in the sales table
CREATE INDEX idx_sales_product
ON sales(product_id);

-- Create an index on store_id in the sales table
CREATE INDEX idx_sales_store
ON sales(store_id);

-- Create an index on date_id in the sales table
CREATE INDEX idx_sales_date
ON sales(date_id);

-- Update statistics for the sales table
ANALYZE sales;

-- Update statistics for the product table
ANALYZE product;

-- Update statistics for the store table
ANALYZE store;

-- Update statistics for the date_dimension table
ANALYZE date_dimension;

-- Analyse the execution plan and execution time of the sales aggregation query
EXPLAIN ANALYZE
SELECT
    product_id,
    SUM(total_amount)
FROM sales
GROUP BY product_id;

-- Create a materialized view containing regional and category-wise sales summaries
CREATE MATERIALIZED VIEW sales_summary AS
SELECT
    st.region,
    p.category,
    SUM(s.quantity) AS total_quantity,
    SUM(s.total_amount) AS total_revenue
FROM sales s
JOIN store st ON s.store_id = st.store_id
JOIN product p ON s.product_id = p.product_id
GROUP BY st.region, p.category;

-- Display the stored regional and category-wise sales summary
SELECT * FROM sales_summary;

-- Refresh the materialized view with updated sales data
REFRESH MATERIALIZED VIEW sales_summary;

-- Generate a final analytical report of sales by region and product category
SELECT
    st.region,
    p.category,
    COUNT(s.sale_id) AS total_transactions,
    SUM(s.quantity) AS total_quantity,
    SUM(s.total_amount) AS total_revenue,
    AVG(s.total_amount) AS average_revenue
FROM sales s
JOIN store st ON s.store_id = st.store_id
JOIN product p ON s.product_id = p.product_id
GROUP BY st.region, p.category
ORDER BY total_revenue DESC;

