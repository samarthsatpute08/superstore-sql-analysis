-- ============================================================
-- PROJECT: Customer Sales Analysis
-- DATASET: Superstore Sales Dataset
-- TOOL: MySQL Workbench
-- AUTHOR: [Your Name]
-- DATE: 2026
-- DESCRIPTION: Exploratory sales analysis to uncover revenue,
--              profit, customer, and product insights.
-- ============================================================

USE Sales_data;

-- ============================================================
-- QUERY 1: Which Category generates the most Revenue?
-- ============================================================

SELECT 
    Category,
    ROUND(SUM(Sales), 2)                          AS Total_Revenue,
    ROUND(SUM(Profit), 2)                         AS Total_Profit,
    ROUND((SUM(Profit) / SUM(Sales)) * 100, 2)    AS Profit_Margin_Pct
FROM superstore
GROUP BY Category
ORDER BY Total_Revenue DESC;

-- INSIGHT: Technology generates the highest revenue but Office Supplies
--          has a higher profit margin. This means Office Supplies is more
--          cost-efficient despite lower sales volume.
--          A business chasing revenue should focus on Technology,
--          but a business optimizing profitability should focus on Office Supplies.

-- ============================================================
-- QUERY 2: Who are the Top 10 Customers by Total Spending?
-- ============================================================

SELECT 
    Customer_Name,
    City,
    Segment,
    ROUND(SUM(Sales), 2)        AS Total_Spent,
    COUNT(DISTINCT Order_ID)    AS Total_Orders,
    ROUND(SUM(Profit), 2)       AS Profit_Generated
FROM superstore
GROUP BY Customer_Name, City, Segment
ORDER BY Total_Spent DESC
LIMIT 10;

-- INSIGHT: Sean Miller is the highest spender but generates NEGATIVE profit
--          for the company, likely due to heavy discounts on Technology products.
--          Tamara Chand is the 2nd highest spender but the MOST profitable customer.
--          This is a classic Revenue vs Profitability trap.

-- ============================================================
-- QUERY 2.1: Deep Dive — Sean Miller vs Tamara Chand
-- ============================================================

SELECT 
    Customer_Name,
    Category,
    ROUND(AVG(Discount), 2)   AS Avg_Discount,
    ROUND(SUM(Sales), 2)      AS Total_Sales,
    ROUND(SUM(Profit), 2)     AS Total_Profit
FROM superstore
WHERE Customer_Name IN ('Sean Miller', 'Tamara Chand')
GROUP BY Customer_Name, Category
ORDER BY Customer_Name, Total_Sales DESC;

-- INSIGHT: Sean Miller buys heavily discounted Technology products,
--          which erodes all profit margins making him a loss-making customer.

-- ============================================================
-- QUERY 3: Which Month had the Highest Sales in 2017?
-- ============================================================

SELECT 
    MONTH(Order_Date)           AS Month_Number,
    MONTHNAME(Order_Date)       AS Month_Name,
    Category,
    COUNT(DISTINCT Order_ID)    AS Total_Orders,
    ROUND(SUM(Sales), 2)        AS Total_Sales
FROM superstore
WHERE YEAR(Order_Date) = 2017
GROUP BY Month_Number, Month_Name, Category
ORDER BY Total_Sales DESC;

-- INSIGHT: November is the highest sales month in 2017 with $117,383.38 in sales
--          and 259 total orders — likely driven by holiday season demand.
--          February is the lowest month with $20,262.32 in sales.
--          This seasonal trend can help the business plan inventory and marketing.

-- ============================================================
-- QUERY 4: Average Order Value per City
-- ============================================================

SELECT  
    City,
    State,
    Region,
    ROUND(AVG(Sales), 2)    AS Avg_Order_Value
FROM superstore
GROUP BY City, State, Region
ORDER BY Avg_Order_Value DESC;

-- INSIGHT: Jamestown in New York (Eastern Region) has the highest
--          average order value at $2,354.40. These high-value cities
--          should be prioritized for premium product marketing.

-- ============================================================
-- QUERY 5: Which Products are Never Ordered?
-- (Using LEFT JOIN technique)
-- ============================================================

-- Step 1: Create a separate products reference table
CREATE TABLE products AS
SELECT DISTINCT 
    Product_ID,
    Product_Name,
    Category,
    Sub_Category
FROM superstore;

-- Step 2: Create an order details table
CREATE TABLE order_details AS
SELECT DISTINCT
    Product_ID,
    Order_ID,
    Sales,
    Quantity,
    Profit
FROM superstore;

-- Step 3: Find products that were never ordered
--         LEFT JOIN keeps all products, NULL on right side = never ordered
SELECT 
    p.Product_ID,
    p.Product_Name,
    p.Category,
    p.Sub_Category
FROM products p
LEFT JOIN order_details o
    ON p.Product_ID = o.Product_ID
WHERE o.Product_ID IS NULL;

-- INSIGHT: Result returns 0 rows — every single product in the
--          Superstore catalog has been ordered at least once.
--          This confirms there is no dead inventory in this dataset.

-- ============================================================
-- END OF ANALYSIS
-- ============================================================
