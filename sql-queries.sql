-- Validation: gross profit by product category (matches DAX)

WITH gross_profit_by_product_category AS (
    SELECT p.CategoryName,
           SUM(s.UnitPrice * s.Quantity) - SUM(s.UnitCost * s.Quantity) AS gross_profit
    FROM Data.Sales s
    JOIN Data.Product p ON s.ProductKey = p.ProductKey
    GROUP BY p.CategoryName
)
SELECT *
FROM gross_profit_by_product_category
ORDER BY gross_profit DESC;

-- Validation: total orders by year (matches DAX)

WITH orders_by_year AS (
    SELECT d.Year,
           COUNT(DISTINCT s.OrderKey) AS total_orders
    FROM Data.Sales s
    JOIN Data.Date d ON s.OrderDate = d.Date
    GROUP BY d.Year
)
SELECT *
FROM orders_by_year
ORDER BY Year;

-- Exploration: top 5 customers by gross profit

WITH top_customers AS (
    SELECT  c.CustomerKey,
            c.GivenName,
            c.Surname,
            SUM(s.UnitPrice * s.Quantity) - SUM(s.UnitCost * s.Quantity) AS gross_profit,
            DENSE_RANK() OVER (ORDER BY SUM(s.UnitPrice * s.Quantity) - SUM(s.UnitCost * s.Quantity) DESC) AS gross_profit_ranking
    FROM Data.Customer c
    JOIN Data.Sales s ON c.CustomerKey = s.CustomerKey
    GROUP BY c.CustomerKey, c.GivenName, c.Surname
)
SELECT *
FROM top_customers
WHERE gross_profit_ranking <= 5
ORDER BY gross_profit_ranking;

-- Exploration: total orders by customer gender

WITH base AS (
    SELECT c.Gender,
           COUNT(DISTINCT s.OrderKey) AS Orders
    FROM Data.Customer c
    JOIN Data.Sales s ON c.CustomerKey = s.CustomerKey
    GROUP BY c.Gender
)
SELECT *
FROM base
ORDER BY Orders DESC;

-- Exploration: % of total gross profit by product category

WITH category_share AS (
    SELECT p.CategoryName,
           SUM(s.UnitPrice * s.Quantity) - SUM(s.UnitCost * s.Quantity) AS gross_profit
    FROM Data.Sales s
    JOIN Data.Product p ON s.ProductKey = p.ProductKey
    GROUP BY p.CategoryName
)
SELECT CategoryName,
       gross_profit,
       100.0 * gross_profit / SUM(gross_profit) OVER () AS percent_of_total
FROM category_share
ORDER BY gross_profit DESC;
