-- QUESTION 1
-- What are the company's total revenue, total profit, number of orders and
-- return rate over the whole period?
WITH
prod AS (
    SELECT CAST(p.ProductKey AS INT)               AS ProductKey,
           p.ProductName                           AS ProductName,
           sc.SubcategoryName                      AS SubcategoryName,
           pc.CategoryName                         AS CategoryName,
           CAST(p.ProductPrice AS DECIMAL(10,4))   AS ProductPrice,
           CAST(p.ProductCost  AS DECIMAL(10,4))   AS ProductCost
    FROM dbo.AdventureWorks_Product_Lookup p
    JOIN dbo.AdventureWorks_Product_Subcategories_Lookup sc
         ON CAST(sc.ProductSubcategoryKey AS INT) = CAST(p.ProductSubcategoryKey AS INT)
    JOIN dbo.AdventureWorks_Product_Categories_Lookup pc
         ON CAST(pc.ProductCategoryKey AS INT) = CAST(sc.ProductCategoryKey AS INT)
),
sd AS (
    SELECT CAST(s.OrderDate AS DATE)                                   AS OrderDate,
           DATEFROMPARTS(YEAR(CAST(s.OrderDate AS DATE)),
                         MONTH(CAST(s.OrderDate AS DATE)), 1)          AS OrderMonth,
           s.OrderNumber                                               AS OrderNumber,
           CAST(s.CustomerKey AS INT)                                  AS CustomerKey,
           pr.ProductKey                                               AS ProductKey,
           pr.ProductName                                              AS ProductName,
           pr.SubcategoryName                                          AS SubcategoryName,
           pr.CategoryName                                             AS CategoryName,
           t.Country                                                   AS Country,
           t.Continent                                                 AS Continent,
           CAST(s.OrderQuantity AS INT)                                AS OrderQuantity,
           CAST(s.OrderQuantity AS INT) * pr.ProductPrice              AS Revenue,
           CAST(s.OrderQuantity AS INT) * pr.ProductCost               AS Cost,
           CAST(s.OrderQuantity AS INT) * (pr.ProductPrice - pr.ProductCost) AS Profit
    FROM (
        SELECT OrderDate, OrderNumber, ProductKey, CustomerKey, TerritoryKey, OrderQuantity FROM dbo.AdventureWorks_Sales_Data_2020
        UNION ALL
        SELECT OrderDate, OrderNumber, ProductKey, CustomerKey, TerritoryKey, OrderQuantity FROM dbo.AdventureWorks_Sales_Data_2021
        UNION ALL
        SELECT OrderDate, OrderNumber, ProductKey, CustomerKey, TerritoryKey, OrderQuantity FROM dbo.AdventureWorks_Sales_Data_2022
    ) s
    JOIN prod pr ON pr.ProductKey = CAST(s.ProductKey AS INT)
    JOIN dbo.AdventureWorks_Territory_Lookup t
         ON CAST(t.SalesTerritoryKey AS INT) = CAST(s.TerritoryKey AS INT)
),
ret_base AS (
    SELECT CAST(ReturnDate AS DATE)     AS ReturnDate,
           CAST(ProductKey AS INT)      AS ProductKey,
           CAST(ReturnQuantity AS INT)  AS ReturnQuantity
    FROM dbo.AdventureWorks_Returns_Data
)
SELECT
    CAST(SUM(Revenue) AS DECIMAL(14,2))                              AS TotalRevenue,
    CAST(SUM(Profit)  AS DECIMAL(14,2))                              AS TotalProfit,
    COUNT(DISTINCT OrderNumber)                                      AS TotalOrders,
    CAST(100.0 * (SELECT SUM(ReturnQuantity) FROM ret_base)
         / SUM(OrderQuantity) AS DECIMAL(5,2))                       AS ReturnRatePct
FROM sd;

-- QUESTION 2a
-- How much revenue does the company make in each year?
-- (2022 contains January to June only.)
WITH
prod AS (
    SELECT CAST(p.ProductKey AS INT)               AS ProductKey,
           p.ProductName                           AS ProductName,
           sc.SubcategoryName                      AS SubcategoryName,
           pc.CategoryName                         AS CategoryName,
           CAST(p.ProductPrice AS DECIMAL(10,4))   AS ProductPrice,
           CAST(p.ProductCost  AS DECIMAL(10,4))   AS ProductCost
    FROM dbo.AdventureWorks_Product_Lookup p
    JOIN dbo.AdventureWorks_Product_Subcategories_Lookup sc
         ON CAST(sc.ProductSubcategoryKey AS INT) = CAST(p.ProductSubcategoryKey AS INT)
    JOIN dbo.AdventureWorks_Product_Categories_Lookup pc
         ON CAST(pc.ProductCategoryKey AS INT) = CAST(sc.ProductCategoryKey AS INT)
),
sd AS (
    SELECT CAST(s.OrderDate AS DATE)                                   AS OrderDate,
           DATEFROMPARTS(YEAR(CAST(s.OrderDate AS DATE)),
                         MONTH(CAST(s.OrderDate AS DATE)), 1)          AS OrderMonth,
           s.OrderNumber                                               AS OrderNumber,
           CAST(s.CustomerKey AS INT)                                  AS CustomerKey,
           pr.ProductKey                                               AS ProductKey,
           pr.ProductName                                              AS ProductName,
           pr.SubcategoryName                                          AS SubcategoryName,
           pr.CategoryName                                             AS CategoryName,
           t.Country                                                   AS Country,
           t.Continent                                                 AS Continent,
           CAST(s.OrderQuantity AS INT)                                AS OrderQuantity,
           CAST(s.OrderQuantity AS INT) * pr.ProductPrice              AS Revenue,
           CAST(s.OrderQuantity AS INT) * pr.ProductCost               AS Cost,
           CAST(s.OrderQuantity AS INT) * (pr.ProductPrice - pr.ProductCost) AS Profit
    FROM (
        SELECT OrderDate, OrderNumber, ProductKey, CustomerKey, TerritoryKey, OrderQuantity FROM dbo.AdventureWorks_Sales_Data_2020
        UNION ALL
        SELECT OrderDate, OrderNumber, ProductKey, CustomerKey, TerritoryKey, OrderQuantity FROM dbo.AdventureWorks_Sales_Data_2021
        UNION ALL
        SELECT OrderDate, OrderNumber, ProductKey, CustomerKey, TerritoryKey, OrderQuantity FROM dbo.AdventureWorks_Sales_Data_2022
    ) s
    JOIN prod pr ON pr.ProductKey = CAST(s.ProductKey AS INT)
    JOIN dbo.AdventureWorks_Territory_Lookup t
         ON CAST(t.SalesTerritoryKey AS INT) = CAST(s.TerritoryKey AS INT)
)
SELECT
    YEAR(OrderDate)                       AS [Year],
    CAST(SUM(Revenue) AS DECIMAL(14,2))   AS Revenue
FROM sd
GROUP BY YEAR(OrderDate)
ORDER BY [Year];

-- QUESTION 2b
-- How much revenue does the company make in each quarter?
WITH
prod AS (
    SELECT CAST(p.ProductKey AS INT)               AS ProductKey,
           p.ProductName                           AS ProductName,
           sc.SubcategoryName                      AS SubcategoryName,
           pc.CategoryName                         AS CategoryName,
           CAST(p.ProductPrice AS DECIMAL(10,4))   AS ProductPrice,
           CAST(p.ProductCost  AS DECIMAL(10,4))   AS ProductCost
    FROM dbo.AdventureWorks_Product_Lookup p
    JOIN dbo.AdventureWorks_Product_Subcategories_Lookup sc
         ON CAST(sc.ProductSubcategoryKey AS INT) = CAST(p.ProductSubcategoryKey AS INT)
    JOIN dbo.AdventureWorks_Product_Categories_Lookup pc
         ON CAST(pc.ProductCategoryKey AS INT) = CAST(sc.ProductCategoryKey AS INT)
),
sd AS (
    SELECT CAST(s.OrderDate AS DATE)                                   AS OrderDate,
           DATEFROMPARTS(YEAR(CAST(s.OrderDate AS DATE)),
                         MONTH(CAST(s.OrderDate AS DATE)), 1)          AS OrderMonth,
           s.OrderNumber                                               AS OrderNumber,
           CAST(s.CustomerKey AS INT)                                  AS CustomerKey,
           pr.ProductKey                                               AS ProductKey,
           pr.ProductName                                              AS ProductName,
           pr.SubcategoryName                                          AS SubcategoryName,
           pr.CategoryName                                             AS CategoryName,
           t.Country                                                   AS Country,
           t.Continent                                                 AS Continent,
           CAST(s.OrderQuantity AS INT)                                AS OrderQuantity,
           CAST(s.OrderQuantity AS INT) * pr.ProductPrice              AS Revenue,
           CAST(s.OrderQuantity AS INT) * pr.ProductCost               AS Cost,
           CAST(s.OrderQuantity AS INT) * (pr.ProductPrice - pr.ProductCost) AS Profit
    FROM (
        SELECT OrderDate, OrderNumber, ProductKey, CustomerKey, TerritoryKey, OrderQuantity FROM dbo.AdventureWorks_Sales_Data_2020
        UNION ALL
        SELECT OrderDate, OrderNumber, ProductKey, CustomerKey, TerritoryKey, OrderQuantity FROM dbo.AdventureWorks_Sales_Data_2021
        UNION ALL
        SELECT OrderDate, OrderNumber, ProductKey, CustomerKey, TerritoryKey, OrderQuantity FROM dbo.AdventureWorks_Sales_Data_2022
    ) s
    JOIN prod pr ON pr.ProductKey = CAST(s.ProductKey AS INT)
    JOIN dbo.AdventureWorks_Territory_Lookup t
         ON CAST(t.SalesTerritoryKey AS INT) = CAST(s.TerritoryKey AS INT)
)
SELECT
    DATEFROMPARTS(YEAR(OrderDate),
                  CASE WHEN MONTH(OrderDate) <= 3 THEN 1
                       WHEN MONTH(OrderDate) <= 6 THEN 4
                       WHEN MONTH(OrderDate) <= 9 THEN 7
                       ELSE 10 END, 1)           AS QuarterStart,
    CAST(SUM(Revenue) AS DECIMAL(14,2))          AS Revenue
FROM sd
GROUP BY DATEFROMPARTS(YEAR(OrderDate),
                  CASE WHEN MONTH(OrderDate) <= 3 THEN 1
                       WHEN MONTH(OrderDate) <= 6 THEN 4
                       WHEN MONTH(OrderDate) <= 9 THEN 7
                       ELSE 10 END, 1)
ORDER BY QuarterStart;

-- QUESTION 2c
-- How much revenue does the company make in each month?
WITH
prod AS (
    SELECT CAST(p.ProductKey AS INT)               AS ProductKey,
           p.ProductName                           AS ProductName,
           sc.SubcategoryName                      AS SubcategoryName,
           pc.CategoryName                         AS CategoryName,
           CAST(p.ProductPrice AS DECIMAL(10,4))   AS ProductPrice,
           CAST(p.ProductCost  AS DECIMAL(10,4))   AS ProductCost
    FROM dbo.AdventureWorks_Product_Lookup p
    JOIN dbo.AdventureWorks_Product_Subcategories_Lookup sc
         ON CAST(sc.ProductSubcategoryKey AS INT) = CAST(p.ProductSubcategoryKey AS INT)
    JOIN dbo.AdventureWorks_Product_Categories_Lookup pc
         ON CAST(pc.ProductCategoryKey AS INT) = CAST(sc.ProductCategoryKey AS INT)
),
sd AS (
    SELECT CAST(s.OrderDate AS DATE)                                   AS OrderDate,
           DATEFROMPARTS(YEAR(CAST(s.OrderDate AS DATE)),
                         MONTH(CAST(s.OrderDate AS DATE)), 1)          AS OrderMonth,
           s.OrderNumber                                               AS OrderNumber,
           CAST(s.CustomerKey AS INT)                                  AS CustomerKey,
           pr.ProductKey                                               AS ProductKey,
           pr.ProductName                                              AS ProductName,
           pr.SubcategoryName                                          AS SubcategoryName,
           pr.CategoryName                                             AS CategoryName,
           t.Country                                                   AS Country,
           t.Continent                                                 AS Continent,
           CAST(s.OrderQuantity AS INT)                                AS OrderQuantity,
           CAST(s.OrderQuantity AS INT) * pr.ProductPrice              AS Revenue,
           CAST(s.OrderQuantity AS INT) * pr.ProductCost               AS Cost,
           CAST(s.OrderQuantity AS INT) * (pr.ProductPrice - pr.ProductCost) AS Profit
    FROM (
        SELECT OrderDate, OrderNumber, ProductKey, CustomerKey, TerritoryKey, OrderQuantity FROM dbo.AdventureWorks_Sales_Data_2020
        UNION ALL
        SELECT OrderDate, OrderNumber, ProductKey, CustomerKey, TerritoryKey, OrderQuantity FROM dbo.AdventureWorks_Sales_Data_2021
        UNION ALL
        SELECT OrderDate, OrderNumber, ProductKey, CustomerKey, TerritoryKey, OrderQuantity FROM dbo.AdventureWorks_Sales_Data_2022
    ) s
    JOIN prod pr ON pr.ProductKey = CAST(s.ProductKey AS INT)
    JOIN dbo.AdventureWorks_Territory_Lookup t
         ON CAST(t.SalesTerritoryKey AS INT) = CAST(s.TerritoryKey AS INT)
)
SELECT
    OrderMonth,
    CAST(SUM(Revenue) AS DECIMAL(14,2))   AS Revenue
FROM sd
GROUP BY OrderMonth
ORDER BY OrderMonth;

-- QUESTION 3
-- How did the latest month perform against the previous month in revenue,
-- orders and returns?
WITH
prod AS (
    SELECT CAST(p.ProductKey AS INT)               AS ProductKey,
           p.ProductName                           AS ProductName,
           sc.SubcategoryName                      AS SubcategoryName,
           pc.CategoryName                         AS CategoryName,
           CAST(p.ProductPrice AS DECIMAL(10,4))   AS ProductPrice,
           CAST(p.ProductCost  AS DECIMAL(10,4))   AS ProductCost
    FROM dbo.AdventureWorks_Product_Lookup p
    JOIN dbo.AdventureWorks_Product_Subcategories_Lookup sc
         ON CAST(sc.ProductSubcategoryKey AS INT) = CAST(p.ProductSubcategoryKey AS INT)
    JOIN dbo.AdventureWorks_Product_Categories_Lookup pc
         ON CAST(pc.ProductCategoryKey AS INT) = CAST(sc.ProductCategoryKey AS INT)
),
sd AS (
    SELECT CAST(s.OrderDate AS DATE)                                   AS OrderDate,
           DATEFROMPARTS(YEAR(CAST(s.OrderDate AS DATE)),
                         MONTH(CAST(s.OrderDate AS DATE)), 1)          AS OrderMonth,
           s.OrderNumber                                               AS OrderNumber,
           CAST(s.CustomerKey AS INT)                                  AS CustomerKey,
           pr.ProductKey                                               AS ProductKey,
           pr.ProductName                                              AS ProductName,
           pr.SubcategoryName                                          AS SubcategoryName,
           pr.CategoryName                                             AS CategoryName,
           t.Country                                                   AS Country,
           t.Continent                                                 AS Continent,
           CAST(s.OrderQuantity AS INT)                                AS OrderQuantity,
           CAST(s.OrderQuantity AS INT) * pr.ProductPrice              AS Revenue,
           CAST(s.OrderQuantity AS INT) * pr.ProductCost               AS Cost,
           CAST(s.OrderQuantity AS INT) * (pr.ProductPrice - pr.ProductCost) AS Profit
    FROM (
        SELECT OrderDate, OrderNumber, ProductKey, CustomerKey, TerritoryKey, OrderQuantity FROM dbo.AdventureWorks_Sales_Data_2020
        UNION ALL
        SELECT OrderDate, OrderNumber, ProductKey, CustomerKey, TerritoryKey, OrderQuantity FROM dbo.AdventureWorks_Sales_Data_2021
        UNION ALL
        SELECT OrderDate, OrderNumber, ProductKey, CustomerKey, TerritoryKey, OrderQuantity FROM dbo.AdventureWorks_Sales_Data_2022
    ) s
    JOIN prod pr ON pr.ProductKey = CAST(s.ProductKey AS INT)
    JOIN dbo.AdventureWorks_Territory_Lookup t
         ON CAST(t.SalesTerritoryKey AS INT) = CAST(s.TerritoryKey AS INT)
),
ret_base AS (
    SELECT CAST(ReturnDate AS DATE)     AS ReturnDate,
           CAST(ProductKey AS INT)      AS ProductKey,
           CAST(ReturnQuantity AS INT)  AS ReturnQuantity
    FROM dbo.AdventureWorks_Returns_Data
),
sales_m AS (
    SELECT OrderMonth                  AS Mth,
           SUM(Revenue)                AS Revenue,
           COUNT(DISTINCT OrderNumber) AS Orders
    FROM sd
    GROUP BY OrderMonth
),
ret_m AS (
    SELECT DATEFROMPARTS(YEAR(ReturnDate), MONTH(ReturnDate), 1) AS Mth,
           COUNT(*)            AS ReturnRows,
           SUM(ReturnQuantity) AS ReturnUnits
    FROM ret_base
    GROUP BY DATEFROMPARTS(YEAR(ReturnDate), MONTH(ReturnDate), 1)
),
joined AS (
    SELECT s.Mth, s.Revenue, s.Orders,
           COALESCE(r.ReturnRows, 0)  AS ReturnRows,
           COALESCE(r.ReturnUnits, 0) AS ReturnUnits,
           LAG(s.Revenue) OVER (ORDER BY s.Mth)                  AS PrevRevenue,
           LAG(s.Orders)  OVER (ORDER BY s.Mth)                  AS PrevOrders,
           LAG(COALESCE(r.ReturnRows, 0)) OVER (ORDER BY s.Mth)  AS PrevReturnRows
    FROM sales_m s
    LEFT JOIN ret_m r ON r.Mth = s.Mth
)
SELECT TOP 1
    Mth                                                              AS MonthStart,
    CAST(Revenue AS DECIMAL(14,2))                                   AS Revenue,
    CAST(PrevRevenue AS DECIMAL(14,2))                               AS PrevMonthRevenue,
    CAST(100.0 * (Revenue - PrevRevenue) / PrevRevenue AS DECIMAL(6,2)) AS RevenueChangePct,
    Orders,
    PrevOrders                                                       AS PrevMonthOrders,
    CAST(100.0 * (Orders - PrevOrders) / PrevOrders AS DECIMAL(6,2)) AS OrdersChangePct,
    ReturnRows                                                       AS Returns,
    PrevReturnRows                                                   AS PrevMonthReturns,
    CAST(100.0 * (ReturnRows - PrevReturnRows) / PrevReturnRows AS DECIMAL(6,2)) AS ReturnsChangePct,
    ReturnUnits
FROM joined
ORDER BY Mth DESC;

-- QUESTION 4
-- How many orders does each product category receive?
WITH
prod AS (
    SELECT CAST(p.ProductKey AS INT)               AS ProductKey,
           p.ProductName                           AS ProductName,
           sc.SubcategoryName                      AS SubcategoryName,
           pc.CategoryName                         AS CategoryName,
           CAST(p.ProductPrice AS DECIMAL(10,4))   AS ProductPrice,
           CAST(p.ProductCost  AS DECIMAL(10,4))   AS ProductCost
    FROM dbo.AdventureWorks_Product_Lookup p
    JOIN dbo.AdventureWorks_Product_Subcategories_Lookup sc
         ON CAST(sc.ProductSubcategoryKey AS INT) = CAST(p.ProductSubcategoryKey AS INT)
    JOIN dbo.AdventureWorks_Product_Categories_Lookup pc
         ON CAST(pc.ProductCategoryKey AS INT) = CAST(sc.ProductCategoryKey AS INT)
),
sd AS (
    SELECT CAST(s.OrderDate AS DATE)                                   AS OrderDate,
           DATEFROMPARTS(YEAR(CAST(s.OrderDate AS DATE)),
                         MONTH(CAST(s.OrderDate AS DATE)), 1)          AS OrderMonth,
           s.OrderNumber                                               AS OrderNumber,
           CAST(s.CustomerKey AS INT)                                  AS CustomerKey,
           pr.ProductKey                                               AS ProductKey,
           pr.ProductName                                              AS ProductName,
           pr.SubcategoryName                                          AS SubcategoryName,
           pr.CategoryName                                             AS CategoryName,
           t.Country                                                   AS Country,
           t.Continent                                                 AS Continent,
           CAST(s.OrderQuantity AS INT)                                AS OrderQuantity,
           CAST(s.OrderQuantity AS INT) * pr.ProductPrice              AS Revenue,
           CAST(s.OrderQuantity AS INT) * pr.ProductCost               AS Cost,
           CAST(s.OrderQuantity AS INT) * (pr.ProductPrice - pr.ProductCost) AS Profit
    FROM (
        SELECT OrderDate, OrderNumber, ProductKey, CustomerKey, TerritoryKey, OrderQuantity FROM dbo.AdventureWorks_Sales_Data_2020
        UNION ALL
        SELECT OrderDate, OrderNumber, ProductKey, CustomerKey, TerritoryKey, OrderQuantity FROM dbo.AdventureWorks_Sales_Data_2021
        UNION ALL
        SELECT OrderDate, OrderNumber, ProductKey, CustomerKey, TerritoryKey, OrderQuantity FROM dbo.AdventureWorks_Sales_Data_2022
    ) s
    JOIN prod pr ON pr.ProductKey = CAST(s.ProductKey AS INT)
    JOIN dbo.AdventureWorks_Territory_Lookup t
         ON CAST(t.SalesTerritoryKey AS INT) = CAST(s.TerritoryKey AS INT)
)
SELECT
    CategoryName,
    COUNT(DISTINCT OrderNumber) AS Orders
FROM sd
GROUP BY CategoryName
ORDER BY Orders DESC;

-- QUESTION 5
-- Which 10 products receive the most orders, and what are their revenue
-- and return rate?
WITH
prod AS (
    SELECT CAST(p.ProductKey AS INT)               AS ProductKey,
           p.ProductName                           AS ProductName,
           sc.SubcategoryName                      AS SubcategoryName,
           pc.CategoryName                         AS CategoryName,
           CAST(p.ProductPrice AS DECIMAL(10,4))   AS ProductPrice,
           CAST(p.ProductCost  AS DECIMAL(10,4))   AS ProductCost
    FROM dbo.AdventureWorks_Product_Lookup p
    JOIN dbo.AdventureWorks_Product_Subcategories_Lookup sc
         ON CAST(sc.ProductSubcategoryKey AS INT) = CAST(p.ProductSubcategoryKey AS INT)
    JOIN dbo.AdventureWorks_Product_Categories_Lookup pc
         ON CAST(pc.ProductCategoryKey AS INT) = CAST(sc.ProductCategoryKey AS INT)
),
sd AS (
    SELECT CAST(s.OrderDate AS DATE)                                   AS OrderDate,
           DATEFROMPARTS(YEAR(CAST(s.OrderDate AS DATE)),
                         MONTH(CAST(s.OrderDate AS DATE)), 1)          AS OrderMonth,
           s.OrderNumber                                               AS OrderNumber,
           CAST(s.CustomerKey AS INT)                                  AS CustomerKey,
           pr.ProductKey                                               AS ProductKey,
           pr.ProductName                                              AS ProductName,
           pr.SubcategoryName                                          AS SubcategoryName,
           pr.CategoryName                                             AS CategoryName,
           t.Country                                                   AS Country,
           t.Continent                                                 AS Continent,
           CAST(s.OrderQuantity AS INT)                                AS OrderQuantity,
           CAST(s.OrderQuantity AS INT) * pr.ProductPrice              AS Revenue,
           CAST(s.OrderQuantity AS INT) * pr.ProductCost               AS Cost,
           CAST(s.OrderQuantity AS INT) * (pr.ProductPrice - pr.ProductCost) AS Profit
    FROM (
        SELECT OrderDate, OrderNumber, ProductKey, CustomerKey, TerritoryKey, OrderQuantity FROM dbo.AdventureWorks_Sales_Data_2020
        UNION ALL
        SELECT OrderDate, OrderNumber, ProductKey, CustomerKey, TerritoryKey, OrderQuantity FROM dbo.AdventureWorks_Sales_Data_2021
        UNION ALL
        SELECT OrderDate, OrderNumber, ProductKey, CustomerKey, TerritoryKey, OrderQuantity FROM dbo.AdventureWorks_Sales_Data_2022
    ) s
    JOIN prod pr ON pr.ProductKey = CAST(s.ProductKey AS INT)
    JOIN dbo.AdventureWorks_Territory_Lookup t
         ON CAST(t.SalesTerritoryKey AS INT) = CAST(s.TerritoryKey AS INT)
),
ret_base AS (
    SELECT CAST(ReturnDate AS DATE)     AS ReturnDate,
           CAST(ProductKey AS INT)      AS ProductKey,
           CAST(ReturnQuantity AS INT)  AS ReturnQuantity
    FROM dbo.AdventureWorks_Returns_Data
),
sold AS (
    SELECT ProductKey, ProductName,
           COUNT(DISTINCT OrderNumber) AS Orders,
           SUM(OrderQuantity)          AS Units,
           SUM(Revenue)                AS Revenue
    FROM sd
    GROUP BY ProductKey, ProductName
),
ret AS (
    SELECT ProductKey, SUM(ReturnQuantity) AS UnitsReturned
    FROM ret_base
    GROUP BY ProductKey
)
SELECT TOP 10
    s.ProductName,
    s.Orders,
    CAST(s.Revenue AS DECIMAL(12,1))                                    AS Revenue,
    CAST(100.0 * COALESCE(r.UnitsReturned, 0) / s.Units AS DECIMAL(5,2)) AS ReturnRatePct
FROM sold s
LEFT JOIN ret r ON r.ProductKey = s.ProductKey
ORDER BY s.Orders DESC, s.ProductName;

-- QUESTION 6
-- Which product type (sub-category) is ordered most, and which product type
-- has the highest return rate?
WITH
prod AS (
    SELECT CAST(p.ProductKey AS INT)               AS ProductKey,
           p.ProductName                           AS ProductName,
           sc.SubcategoryName                      AS SubcategoryName,
           pc.CategoryName                         AS CategoryName,
           CAST(p.ProductPrice AS DECIMAL(10,4))   AS ProductPrice,
           CAST(p.ProductCost  AS DECIMAL(10,4))   AS ProductCost
    FROM dbo.AdventureWorks_Product_Lookup p
    JOIN dbo.AdventureWorks_Product_Subcategories_Lookup sc
         ON CAST(sc.ProductSubcategoryKey AS INT) = CAST(p.ProductSubcategoryKey AS INT)
    JOIN dbo.AdventureWorks_Product_Categories_Lookup pc
         ON CAST(pc.ProductCategoryKey AS INT) = CAST(sc.ProductCategoryKey AS INT)
),
sd AS (
    SELECT CAST(s.OrderDate AS DATE)                                   AS OrderDate,
           DATEFROMPARTS(YEAR(CAST(s.OrderDate AS DATE)),
                         MONTH(CAST(s.OrderDate AS DATE)), 1)          AS OrderMonth,
           s.OrderNumber                                               AS OrderNumber,
           CAST(s.CustomerKey AS INT)                                  AS CustomerKey,
           pr.ProductKey                                               AS ProductKey,
           pr.ProductName                                              AS ProductName,
           pr.SubcategoryName                                          AS SubcategoryName,
           pr.CategoryName                                             AS CategoryName,
           t.Country                                                   AS Country,
           t.Continent                                                 AS Continent,
           CAST(s.OrderQuantity AS INT)                                AS OrderQuantity,
           CAST(s.OrderQuantity AS INT) * pr.ProductPrice              AS Revenue,
           CAST(s.OrderQuantity AS INT) * pr.ProductCost               AS Cost,
           CAST(s.OrderQuantity AS INT) * (pr.ProductPrice - pr.ProductCost) AS Profit
    FROM (
        SELECT OrderDate, OrderNumber, ProductKey, CustomerKey, TerritoryKey, OrderQuantity FROM dbo.AdventureWorks_Sales_Data_2020
        UNION ALL
        SELECT OrderDate, OrderNumber, ProductKey, CustomerKey, TerritoryKey, OrderQuantity FROM dbo.AdventureWorks_Sales_Data_2021
        UNION ALL
        SELECT OrderDate, OrderNumber, ProductKey, CustomerKey, TerritoryKey, OrderQuantity FROM dbo.AdventureWorks_Sales_Data_2022
    ) s
    JOIN prod pr ON pr.ProductKey = CAST(s.ProductKey AS INT)
    JOIN dbo.AdventureWorks_Territory_Lookup t
         ON CAST(t.SalesTerritoryKey AS INT) = CAST(s.TerritoryKey AS INT)
),
ret_base AS (
    SELECT CAST(ReturnDate AS DATE)     AS ReturnDate,
           CAST(ProductKey AS INT)      AS ProductKey,
           CAST(ReturnQuantity AS INT)  AS ReturnQuantity
    FROM dbo.AdventureWorks_Returns_Data
),
ordered AS (
    SELECT TOP 1 SubcategoryName, COUNT(DISTINCT OrderNumber) AS Orders
    FROM sd
    GROUP BY SubcategoryName
    ORDER BY COUNT(DISTINCT OrderNumber) DESC, SubcategoryName
),
sold AS (
    SELECT SubcategoryName, SUM(OrderQuantity) AS Units
    FROM sd
    GROUP BY SubcategoryName
),
ret AS (
    SELECT pr.SubcategoryName, SUM(r.ReturnQuantity) AS UnitsReturned
    FROM ret_base r
    JOIN prod pr ON pr.ProductKey = r.ProductKey
    GROUP BY pr.SubcategoryName
),
returned AS (
    SELECT TOP 1 s.SubcategoryName,
           100.0 * r.UnitsReturned / s.Units AS ReturnRatePct
    FROM sold s
    JOIN ret r ON r.SubcategoryName = s.SubcategoryName
    ORDER BY 100.0 * r.UnitsReturned / s.Units DESC
)
SELECT
    o.SubcategoryName                          AS MostOrderedProductType,
    o.Orders,
    x.SubcategoryName                          AS MostReturnedProductType,
    CAST(x.ReturnRatePct AS DECIMAL(5,2))      AS ReturnRatePct
FROM ordered o
CROSS JOIN returned x;

-- QUESTION 7a
-- How many orders come from each country?
WITH
prod AS (
    SELECT CAST(p.ProductKey AS INT)               AS ProductKey,
           p.ProductName                           AS ProductName,
           sc.SubcategoryName                      AS SubcategoryName,
           pc.CategoryName                         AS CategoryName,
           CAST(p.ProductPrice AS DECIMAL(10,4))   AS ProductPrice,
           CAST(p.ProductCost  AS DECIMAL(10,4))   AS ProductCost
    FROM dbo.AdventureWorks_Product_Lookup p
    JOIN dbo.AdventureWorks_Product_Subcategories_Lookup sc
         ON CAST(sc.ProductSubcategoryKey AS INT) = CAST(p.ProductSubcategoryKey AS INT)
    JOIN dbo.AdventureWorks_Product_Categories_Lookup pc
         ON CAST(pc.ProductCategoryKey AS INT) = CAST(sc.ProductCategoryKey AS INT)
),
sd AS (
    SELECT CAST(s.OrderDate AS DATE)                                   AS OrderDate,
           DATEFROMPARTS(YEAR(CAST(s.OrderDate AS DATE)),
                         MONTH(CAST(s.OrderDate AS DATE)), 1)          AS OrderMonth,
           s.OrderNumber                                               AS OrderNumber,
           CAST(s.CustomerKey AS INT)                                  AS CustomerKey,
           pr.ProductKey                                               AS ProductKey,
           pr.ProductName                                              AS ProductName,
           pr.SubcategoryName                                          AS SubcategoryName,
           pr.CategoryName                                             AS CategoryName,
           t.Country                                                   AS Country,
           t.Continent                                                 AS Continent,
           CAST(s.OrderQuantity AS INT)                                AS OrderQuantity,
           CAST(s.OrderQuantity AS INT) * pr.ProductPrice              AS Revenue,
           CAST(s.OrderQuantity AS INT) * pr.ProductCost               AS Cost,
           CAST(s.OrderQuantity AS INT) * (pr.ProductPrice - pr.ProductCost) AS Profit
    FROM (
        SELECT OrderDate, OrderNumber, ProductKey, CustomerKey, TerritoryKey, OrderQuantity FROM dbo.AdventureWorks_Sales_Data_2020
        UNION ALL
        SELECT OrderDate, OrderNumber, ProductKey, CustomerKey, TerritoryKey, OrderQuantity FROM dbo.AdventureWorks_Sales_Data_2021
        UNION ALL
        SELECT OrderDate, OrderNumber, ProductKey, CustomerKey, TerritoryKey, OrderQuantity FROM dbo.AdventureWorks_Sales_Data_2022
    ) s
    JOIN prod pr ON pr.ProductKey = CAST(s.ProductKey AS INT)
    JOIN dbo.AdventureWorks_Territory_Lookup t
         ON CAST(t.SalesTerritoryKey AS INT) = CAST(s.TerritoryKey AS INT)
)
SELECT
    Country,
    COUNT(DISTINCT OrderNumber) AS Orders
FROM sd
GROUP BY Country
ORDER BY Orders DESC;

-- QUESTION 7b
-- How many orders come from each continent?
WITH
prod AS (
    SELECT CAST(p.ProductKey AS INT)               AS ProductKey,
           p.ProductName                           AS ProductName,
           sc.SubcategoryName                      AS SubcategoryName,
           pc.CategoryName                         AS CategoryName,
           CAST(p.ProductPrice AS DECIMAL(10,4))   AS ProductPrice,
           CAST(p.ProductCost  AS DECIMAL(10,4))   AS ProductCost
    FROM dbo.AdventureWorks_Product_Lookup p
    JOIN dbo.AdventureWorks_Product_Subcategories_Lookup sc
         ON CAST(sc.ProductSubcategoryKey AS INT) = CAST(p.ProductSubcategoryKey AS INT)
    JOIN dbo.AdventureWorks_Product_Categories_Lookup pc
         ON CAST(pc.ProductCategoryKey AS INT) = CAST(sc.ProductCategoryKey AS INT)
),
sd AS (
    SELECT CAST(s.OrderDate AS DATE)                                   AS OrderDate,
           DATEFROMPARTS(YEAR(CAST(s.OrderDate AS DATE)),
                         MONTH(CAST(s.OrderDate AS DATE)), 1)          AS OrderMonth,
           s.OrderNumber                                               AS OrderNumber,
           CAST(s.CustomerKey AS INT)                                  AS CustomerKey,
           pr.ProductKey                                               AS ProductKey,
           pr.ProductName                                              AS ProductName,
           pr.SubcategoryName                                          AS SubcategoryName,
           pr.CategoryName                                             AS CategoryName,
           t.Country                                                   AS Country,
           t.Continent                                                 AS Continent,
           CAST(s.OrderQuantity AS INT)                                AS OrderQuantity,
           CAST(s.OrderQuantity AS INT) * pr.ProductPrice              AS Revenue,
           CAST(s.OrderQuantity AS INT) * pr.ProductCost               AS Cost,
           CAST(s.OrderQuantity AS INT) * (pr.ProductPrice - pr.ProductCost) AS Profit
    FROM (
        SELECT OrderDate, OrderNumber, ProductKey, CustomerKey, TerritoryKey, OrderQuantity FROM dbo.AdventureWorks_Sales_Data_2020
        UNION ALL
        SELECT OrderDate, OrderNumber, ProductKey, CustomerKey, TerritoryKey, OrderQuantity FROM dbo.AdventureWorks_Sales_Data_2021
        UNION ALL
        SELECT OrderDate, OrderNumber, ProductKey, CustomerKey, TerritoryKey, OrderQuantity FROM dbo.AdventureWorks_Sales_Data_2022
    ) s
    JOIN prod pr ON pr.ProductKey = CAST(s.ProductKey AS INT)
    JOIN dbo.AdventureWorks_Territory_Lookup t
         ON CAST(t.SalesTerritoryKey AS INT) = CAST(s.TerritoryKey AS INT)
)
SELECT
    Continent,
    COUNT(DISTINCT OrderNumber) AS Orders
FROM sd
GROUP BY Continent
ORDER BY Orders DESC;

-- QUESTION 8
-- For one selected product, how do the latest month's orders, revenue and
-- profit compare with the monthly target, where the target is the previous
-- month's figure plus 10%?
DECLARE @ProductName NVARCHAR(100) = N'Sport-100 Helmet, Red';

WITH
prod AS (
    SELECT CAST(p.ProductKey AS INT)               AS ProductKey,
           p.ProductName                           AS ProductName,
           sc.SubcategoryName                      AS SubcategoryName,
           pc.CategoryName                         AS CategoryName,
           CAST(p.ProductPrice AS DECIMAL(10,4))   AS ProductPrice,
           CAST(p.ProductCost  AS DECIMAL(10,4))   AS ProductCost
    FROM dbo.AdventureWorks_Product_Lookup p
    JOIN dbo.AdventureWorks_Product_Subcategories_Lookup sc
         ON CAST(sc.ProductSubcategoryKey AS INT) = CAST(p.ProductSubcategoryKey AS INT)
    JOIN dbo.AdventureWorks_Product_Categories_Lookup pc
         ON CAST(pc.ProductCategoryKey AS INT) = CAST(sc.ProductCategoryKey AS INT)
),
sd AS (
    SELECT CAST(s.OrderDate AS DATE)                                   AS OrderDate,
           DATEFROMPARTS(YEAR(CAST(s.OrderDate AS DATE)),
                         MONTH(CAST(s.OrderDate AS DATE)), 1)          AS OrderMonth,
           s.OrderNumber                                               AS OrderNumber,
           CAST(s.CustomerKey AS INT)                                  AS CustomerKey,
           pr.ProductKey                                               AS ProductKey,
           pr.ProductName                                              AS ProductName,
           pr.SubcategoryName                                          AS SubcategoryName,
           pr.CategoryName                                             AS CategoryName,
           t.Country                                                   AS Country,
           t.Continent                                                 AS Continent,
           CAST(s.OrderQuantity AS INT)                                AS OrderQuantity,
           CAST(s.OrderQuantity AS INT) * pr.ProductPrice              AS Revenue,
           CAST(s.OrderQuantity AS INT) * pr.ProductCost               AS Cost,
           CAST(s.OrderQuantity AS INT) * (pr.ProductPrice - pr.ProductCost) AS Profit
    FROM (
        SELECT OrderDate, OrderNumber, ProductKey, CustomerKey, TerritoryKey, OrderQuantity FROM dbo.AdventureWorks_Sales_Data_2020
        UNION ALL
        SELECT OrderDate, OrderNumber, ProductKey, CustomerKey, TerritoryKey, OrderQuantity FROM dbo.AdventureWorks_Sales_Data_2021
        UNION ALL
        SELECT OrderDate, OrderNumber, ProductKey, CustomerKey, TerritoryKey, OrderQuantity FROM dbo.AdventureWorks_Sales_Data_2022
    ) s
    JOIN prod pr ON pr.ProductKey = CAST(s.ProductKey AS INT)
    JOIN dbo.AdventureWorks_Territory_Lookup t
         ON CAST(t.SalesTerritoryKey AS INT) = CAST(s.TerritoryKey AS INT)
),
monthly AS (
    SELECT OrderMonth,
           COUNT(DISTINCT OrderNumber) AS Orders,
           SUM(Revenue)                AS Revenue,
           SUM(Profit)                 AS Profit
    FROM sd
    WHERE ProductName = @ProductName
    GROUP BY OrderMonth
),
with_prev AS (
    SELECT OrderMonth, Orders, Revenue, Profit,
           LAG(Orders)  OVER (ORDER BY OrderMonth) AS PrevOrders,
           LAG(Revenue) OVER (ORDER BY OrderMonth) AS PrevRevenue,
           LAG(Profit)  OVER (ORDER BY OrderMonth) AS PrevProfit
    FROM monthly
)
SELECT TOP 1
    OrderMonth,
    Orders,
    CAST(PrevOrders * 1.10 AS DECIMAL(10,0))                 AS OrdersTarget,
    CAST(Revenue AS DECIMAL(12,1))                           AS Revenue,
    CAST(PrevRevenue * 1.10 AS DECIMAL(12,0))                AS RevenueTarget,
    CAST(Profit AS DECIMAL(12,0))                            AS Profit,
    CAST(PrevProfit * 1.10 AS DECIMAL(12,0))                 AS ProfitTarget
FROM with_prev
ORDER BY OrderMonth DESC;

-- QUESTION 9
-- For one selected product, how does profit move month by month, and how
-- would it change if the price were adjusted by a given percentage?
DECLARE @ProductName NVARCHAR(100) = N'Sport-100 Helmet, Red';
DECLARE @PriceAdj    DECIMAL(5,2)  = 0.10;

WITH
prod AS (
    SELECT CAST(p.ProductKey AS INT)               AS ProductKey,
           p.ProductName                           AS ProductName,
           sc.SubcategoryName                      AS SubcategoryName,
           pc.CategoryName                         AS CategoryName,
           CAST(p.ProductPrice AS DECIMAL(10,4))   AS ProductPrice,
           CAST(p.ProductCost  AS DECIMAL(10,4))   AS ProductCost
    FROM dbo.AdventureWorks_Product_Lookup p
    JOIN dbo.AdventureWorks_Product_Subcategories_Lookup sc
         ON CAST(sc.ProductSubcategoryKey AS INT) = CAST(p.ProductSubcategoryKey AS INT)
    JOIN dbo.AdventureWorks_Product_Categories_Lookup pc
         ON CAST(pc.ProductCategoryKey AS INT) = CAST(sc.ProductCategoryKey AS INT)
),
sd AS (
    SELECT CAST(s.OrderDate AS DATE)                                   AS OrderDate,
           DATEFROMPARTS(YEAR(CAST(s.OrderDate AS DATE)),
                         MONTH(CAST(s.OrderDate AS DATE)), 1)          AS OrderMonth,
           s.OrderNumber                                               AS OrderNumber,
           CAST(s.CustomerKey AS INT)                                  AS CustomerKey,
           pr.ProductKey                                               AS ProductKey,
           pr.ProductName                                              AS ProductName,
           pr.SubcategoryName                                          AS SubcategoryName,
           pr.CategoryName                                             AS CategoryName,
           t.Country                                                   AS Country,
           t.Continent                                                 AS Continent,
           CAST(s.OrderQuantity AS INT)                                AS OrderQuantity,
           CAST(s.OrderQuantity AS INT) * pr.ProductPrice              AS Revenue,
           CAST(s.OrderQuantity AS INT) * pr.ProductCost               AS Cost,
           CAST(s.OrderQuantity AS INT) * (pr.ProductPrice - pr.ProductCost) AS Profit
    FROM (
        SELECT OrderDate, OrderNumber, ProductKey, CustomerKey, TerritoryKey, OrderQuantity FROM dbo.AdventureWorks_Sales_Data_2020
        UNION ALL
        SELECT OrderDate, OrderNumber, ProductKey, CustomerKey, TerritoryKey, OrderQuantity FROM dbo.AdventureWorks_Sales_Data_2021
        UNION ALL
        SELECT OrderDate, OrderNumber, ProductKey, CustomerKey, TerritoryKey, OrderQuantity FROM dbo.AdventureWorks_Sales_Data_2022
    ) s
    JOIN prod pr ON pr.ProductKey = CAST(s.ProductKey AS INT)
    JOIN dbo.AdventureWorks_Territory_Lookup t
         ON CAST(t.SalesTerritoryKey AS INT) = CAST(s.TerritoryKey AS INT)
)
SELECT
    OrderMonth,
    CAST(SUM(Profit) AS DECIMAL(12,2))                                AS TotalProfit,
    CAST(SUM(Revenue) * (1 + @PriceAdj) - SUM(Cost) AS DECIMAL(12,2)) AS AdjustedProfit
FROM sd
WHERE ProductName = @ProductName
GROUP BY OrderMonth
ORDER BY OrderMonth;

-- QUESTION 10
-- For one selected product, how do orders, revenue, profit, returns and
-- return rate change month by month?
DECLARE @ProductName NVARCHAR(100) = N'Sport-100 Helmet, Red';

WITH
prod AS (
    SELECT CAST(p.ProductKey AS INT)               AS ProductKey,
           p.ProductName                           AS ProductName,
           sc.SubcategoryName                      AS SubcategoryName,
           pc.CategoryName                         AS CategoryName,
           CAST(p.ProductPrice AS DECIMAL(10,4))   AS ProductPrice,
           CAST(p.ProductCost  AS DECIMAL(10,4))   AS ProductCost
    FROM dbo.AdventureWorks_Product_Lookup p
    JOIN dbo.AdventureWorks_Product_Subcategories_Lookup sc
         ON CAST(sc.ProductSubcategoryKey AS INT) = CAST(p.ProductSubcategoryKey AS INT)
    JOIN dbo.AdventureWorks_Product_Categories_Lookup pc
         ON CAST(pc.ProductCategoryKey AS INT) = CAST(sc.ProductCategoryKey AS INT)
),
sd AS (
    SELECT CAST(s.OrderDate AS DATE)                                   AS OrderDate,
           DATEFROMPARTS(YEAR(CAST(s.OrderDate AS DATE)),
                         MONTH(CAST(s.OrderDate AS DATE)), 1)          AS OrderMonth,
           s.OrderNumber                                               AS OrderNumber,
           CAST(s.CustomerKey AS INT)                                  AS CustomerKey,
           pr.ProductKey                                               AS ProductKey,
           pr.ProductName                                              AS ProductName,
           pr.SubcategoryName                                          AS SubcategoryName,
           pr.CategoryName                                             AS CategoryName,
           t.Country                                                   AS Country,
           t.Continent                                                 AS Continent,
           CAST(s.OrderQuantity AS INT)                                AS OrderQuantity,
           CAST(s.OrderQuantity AS INT) * pr.ProductPrice              AS Revenue,
           CAST(s.OrderQuantity AS INT) * pr.ProductCost               AS Cost,
           CAST(s.OrderQuantity AS INT) * (pr.ProductPrice - pr.ProductCost) AS Profit
    FROM (
        SELECT OrderDate, OrderNumber, ProductKey, CustomerKey, TerritoryKey, OrderQuantity FROM dbo.AdventureWorks_Sales_Data_2020
        UNION ALL
        SELECT OrderDate, OrderNumber, ProductKey, CustomerKey, TerritoryKey, OrderQuantity FROM dbo.AdventureWorks_Sales_Data_2021
        UNION ALL
        SELECT OrderDate, OrderNumber, ProductKey, CustomerKey, TerritoryKey, OrderQuantity FROM dbo.AdventureWorks_Sales_Data_2022
    ) s
    JOIN prod pr ON pr.ProductKey = CAST(s.ProductKey AS INT)
    JOIN dbo.AdventureWorks_Territory_Lookup t
         ON CAST(t.SalesTerritoryKey AS INT) = CAST(s.TerritoryKey AS INT)
),
ret_base AS (
    SELECT CAST(ReturnDate AS DATE)     AS ReturnDate,
           CAST(ProductKey AS INT)      AS ProductKey,
           CAST(ReturnQuantity AS INT)  AS ReturnQuantity
    FROM dbo.AdventureWorks_Returns_Data
),
sales_m AS (
    SELECT OrderMonth,
           COUNT(DISTINCT OrderNumber) AS Orders,
           SUM(OrderQuantity)          AS Units,
           SUM(Revenue)                AS Revenue,
           SUM(Profit)                 AS Profit
    FROM sd
    WHERE ProductName = @ProductName
    GROUP BY OrderMonth
),
ret_m AS (
    SELECT DATEFROMPARTS(YEAR(r.ReturnDate), MONTH(r.ReturnDate), 1) AS OrderMonth,
           COUNT(*)              AS Returns,
           SUM(r.ReturnQuantity) AS ReturnUnits
    FROM ret_base r
    JOIN prod pr ON pr.ProductKey = r.ProductKey
    WHERE pr.ProductName = @ProductName
    GROUP BY DATEFROMPARTS(YEAR(r.ReturnDate), MONTH(r.ReturnDate), 1)
)
SELECT
    s.OrderMonth,
    s.Orders,
    CAST(s.Revenue AS DECIMAL(12,2))                                          AS Revenue,
    CAST(s.Profit  AS DECIMAL(12,2))                                          AS Profit,
    COALESCE(r.Returns, 0)                                                    AS Returns,
    CAST(100.0 * COALESCE(r.ReturnUnits, 0) / s.Units AS DECIMAL(5,2))        AS ReturnRatePct
FROM sales_m s
LEFT JOIN ret_m r ON r.OrderMonth = s.OrderMonth
ORDER BY s.OrderMonth;

-- QUESTION 11
-- How many unique customers does the company have, and how much revenue does
-- it earn per customer?
WITH
prod AS (
    SELECT CAST(p.ProductKey AS INT)               AS ProductKey,
           p.ProductName                           AS ProductName,
           sc.SubcategoryName                      AS SubcategoryName,
           pc.CategoryName                         AS CategoryName,
           CAST(p.ProductPrice AS DECIMAL(10,4))   AS ProductPrice,
           CAST(p.ProductCost  AS DECIMAL(10,4))   AS ProductCost
    FROM dbo.AdventureWorks_Product_Lookup p
    JOIN dbo.AdventureWorks_Product_Subcategories_Lookup sc
         ON CAST(sc.ProductSubcategoryKey AS INT) = CAST(p.ProductSubcategoryKey AS INT)
    JOIN dbo.AdventureWorks_Product_Categories_Lookup pc
         ON CAST(pc.ProductCategoryKey AS INT) = CAST(sc.ProductCategoryKey AS INT)
),
sd AS (
    SELECT CAST(s.OrderDate AS DATE)                                   AS OrderDate,
           DATEFROMPARTS(YEAR(CAST(s.OrderDate AS DATE)),
                         MONTH(CAST(s.OrderDate AS DATE)), 1)          AS OrderMonth,
           s.OrderNumber                                               AS OrderNumber,
           CAST(s.CustomerKey AS INT)                                  AS CustomerKey,
           pr.ProductKey                                               AS ProductKey,
           pr.ProductName                                              AS ProductName,
           pr.SubcategoryName                                          AS SubcategoryName,
           pr.CategoryName                                             AS CategoryName,
           t.Country                                                   AS Country,
           t.Continent                                                 AS Continent,
           CAST(s.OrderQuantity AS INT)                                AS OrderQuantity,
           CAST(s.OrderQuantity AS INT) * pr.ProductPrice              AS Revenue,
           CAST(s.OrderQuantity AS INT) * pr.ProductCost               AS Cost,
           CAST(s.OrderQuantity AS INT) * (pr.ProductPrice - pr.ProductCost) AS Profit
    FROM (
        SELECT OrderDate, OrderNumber, ProductKey, CustomerKey, TerritoryKey, OrderQuantity FROM dbo.AdventureWorks_Sales_Data_2020
        UNION ALL
        SELECT OrderDate, OrderNumber, ProductKey, CustomerKey, TerritoryKey, OrderQuantity FROM dbo.AdventureWorks_Sales_Data_2021
        UNION ALL
        SELECT OrderDate, OrderNumber, ProductKey, CustomerKey, TerritoryKey, OrderQuantity FROM dbo.AdventureWorks_Sales_Data_2022
    ) s
    JOIN prod pr ON pr.ProductKey = CAST(s.ProductKey AS INT)
    JOIN dbo.AdventureWorks_Territory_Lookup t
         ON CAST(t.SalesTerritoryKey AS INT) = CAST(s.TerritoryKey AS INT)
)
SELECT
    COUNT(DISTINCT CustomerKey)                                          AS UniqueCustomers,
    CAST(SUM(Revenue) / COUNT(DISTINCT CustomerKey) AS DECIMAL(10,2))    AS RevenuePerCustomer
FROM sd;

-- QUESTION 12
-- How do the number of active customers and the revenue per customer change
-- month by month?
WITH
prod AS (
    SELECT CAST(p.ProductKey AS INT)               AS ProductKey,
           p.ProductName                           AS ProductName,
           sc.SubcategoryName                      AS SubcategoryName,
           pc.CategoryName                         AS CategoryName,
           CAST(p.ProductPrice AS DECIMAL(10,4))   AS ProductPrice,
           CAST(p.ProductCost  AS DECIMAL(10,4))   AS ProductCost
    FROM dbo.AdventureWorks_Product_Lookup p
    JOIN dbo.AdventureWorks_Product_Subcategories_Lookup sc
         ON CAST(sc.ProductSubcategoryKey AS INT) = CAST(p.ProductSubcategoryKey AS INT)
    JOIN dbo.AdventureWorks_Product_Categories_Lookup pc
         ON CAST(pc.ProductCategoryKey AS INT) = CAST(sc.ProductCategoryKey AS INT)
),
sd AS (
    SELECT CAST(s.OrderDate AS DATE)                                   AS OrderDate,
           DATEFROMPARTS(YEAR(CAST(s.OrderDate AS DATE)),
                         MONTH(CAST(s.OrderDate AS DATE)), 1)          AS OrderMonth,
           s.OrderNumber                                               AS OrderNumber,
           CAST(s.CustomerKey AS INT)                                  AS CustomerKey,
           pr.ProductKey                                               AS ProductKey,
           pr.ProductName                                              AS ProductName,
           pr.SubcategoryName                                          AS SubcategoryName,
           pr.CategoryName                                             AS CategoryName,
           t.Country                                                   AS Country,
           t.Continent                                                 AS Continent,
           CAST(s.OrderQuantity AS INT)                                AS OrderQuantity,
           CAST(s.OrderQuantity AS INT) * pr.ProductPrice              AS Revenue,
           CAST(s.OrderQuantity AS INT) * pr.ProductCost               AS Cost,
           CAST(s.OrderQuantity AS INT) * (pr.ProductPrice - pr.ProductCost) AS Profit
    FROM (
        SELECT OrderDate, OrderNumber, ProductKey, CustomerKey, TerritoryKey, OrderQuantity FROM dbo.AdventureWorks_Sales_Data_2020
        UNION ALL
        SELECT OrderDate, OrderNumber, ProductKey, CustomerKey, TerritoryKey, OrderQuantity FROM dbo.AdventureWorks_Sales_Data_2021
        UNION ALL
        SELECT OrderDate, OrderNumber, ProductKey, CustomerKey, TerritoryKey, OrderQuantity FROM dbo.AdventureWorks_Sales_Data_2022
    ) s
    JOIN prod pr ON pr.ProductKey = CAST(s.ProductKey AS INT)
    JOIN dbo.AdventureWorks_Territory_Lookup t
         ON CAST(t.SalesTerritoryKey AS INT) = CAST(s.TerritoryKey AS INT)
)
SELECT
    OrderMonth,
    COUNT(DISTINCT CustomerKey)                                          AS TotalCustomers,
    CAST(SUM(Revenue) / COUNT(DISTINCT CustomerKey) AS DECIMAL(10,2))    AS RevenuePerCustomer
FROM sd
GROUP BY OrderMonth
ORDER BY OrderMonth;

-- QUESTION 13
-- How many orders come from each income level?
-- (Income levels follow the dashboard's Income Level column:
--  Very High 150K+, High 100K+, Average 50K+, Low below 50K.)
WITH
prod AS (
    SELECT CAST(p.ProductKey AS INT)               AS ProductKey,
           p.ProductName                           AS ProductName,
           sc.SubcategoryName                      AS SubcategoryName,
           pc.CategoryName                         AS CategoryName,
           CAST(p.ProductPrice AS DECIMAL(10,4))   AS ProductPrice,
           CAST(p.ProductCost  AS DECIMAL(10,4))   AS ProductCost
    FROM dbo.AdventureWorks_Product_Lookup p
    JOIN dbo.AdventureWorks_Product_Subcategories_Lookup sc
         ON CAST(sc.ProductSubcategoryKey AS INT) = CAST(p.ProductSubcategoryKey AS INT)
    JOIN dbo.AdventureWorks_Product_Categories_Lookup pc
         ON CAST(pc.ProductCategoryKey AS INT) = CAST(sc.ProductCategoryKey AS INT)
),
sd AS (
    SELECT CAST(s.OrderDate AS DATE)                                   AS OrderDate,
           DATEFROMPARTS(YEAR(CAST(s.OrderDate AS DATE)),
                         MONTH(CAST(s.OrderDate AS DATE)), 1)          AS OrderMonth,
           s.OrderNumber                                               AS OrderNumber,
           CAST(s.CustomerKey AS INT)                                  AS CustomerKey,
           pr.ProductKey                                               AS ProductKey,
           pr.ProductName                                              AS ProductName,
           pr.SubcategoryName                                          AS SubcategoryName,
           pr.CategoryName                                             AS CategoryName,
           t.Country                                                   AS Country,
           t.Continent                                                 AS Continent,
           CAST(s.OrderQuantity AS INT)                                AS OrderQuantity,
           CAST(s.OrderQuantity AS INT) * pr.ProductPrice              AS Revenue,
           CAST(s.OrderQuantity AS INT) * pr.ProductCost               AS Cost,
           CAST(s.OrderQuantity AS INT) * (pr.ProductPrice - pr.ProductCost) AS Profit
    FROM (
        SELECT OrderDate, OrderNumber, ProductKey, CustomerKey, TerritoryKey, OrderQuantity FROM dbo.AdventureWorks_Sales_Data_2020
        UNION ALL
        SELECT OrderDate, OrderNumber, ProductKey, CustomerKey, TerritoryKey, OrderQuantity FROM dbo.AdventureWorks_Sales_Data_2021
        UNION ALL
        SELECT OrderDate, OrderNumber, ProductKey, CustomerKey, TerritoryKey, OrderQuantity FROM dbo.AdventureWorks_Sales_Data_2022
    ) s
    JOIN prod pr ON pr.ProductKey = CAST(s.ProductKey AS INT)
    JOIN dbo.AdventureWorks_Territory_Lookup t
         ON CAST(t.SalesTerritoryKey AS INT) = CAST(s.TerritoryKey AS INT)
),
customers AS (
    SELECT TRY_CAST(CustomerKey AS INT)  AS CustomerKey,
           Prefix, FirstName, LastName,
           TRY_CAST(AnnualIncome AS INT) AS AnnualIncome,
           Occupation
    FROM dbo.AdventureWorks_Customer_Lookup
    WHERE TRY_CAST(CustomerKey AS INT) IS NOT NULL
),
cust_level AS (
    SELECT CustomerKey,
           CASE WHEN AnnualIncome >= 150000 THEN 'Very High'
                WHEN AnnualIncome >= 100000 THEN 'High'
                WHEN AnnualIncome >=  50000 THEN 'Average'
                ELSE 'Low' END AS IncomeLevel
    FROM customers
)
SELECT
    c.IncomeLevel,
    COUNT(DISTINCT v.OrderNumber) AS Orders
FROM sd v
JOIN cust_level c ON c.CustomerKey = v.CustomerKey
GROUP BY c.IncomeLevel
ORDER BY Orders DESC;

-- QUESTION 14
-- How many orders come from each occupation?
WITH
prod AS (
    SELECT CAST(p.ProductKey AS INT)               AS ProductKey,
           p.ProductName                           AS ProductName,
           sc.SubcategoryName                      AS SubcategoryName,
           pc.CategoryName                         AS CategoryName,
           CAST(p.ProductPrice AS DECIMAL(10,4))   AS ProductPrice,
           CAST(p.ProductCost  AS DECIMAL(10,4))   AS ProductCost
    FROM dbo.AdventureWorks_Product_Lookup p
    JOIN dbo.AdventureWorks_Product_Subcategories_Lookup sc
         ON CAST(sc.ProductSubcategoryKey AS INT) = CAST(p.ProductSubcategoryKey AS INT)
    JOIN dbo.AdventureWorks_Product_Categories_Lookup pc
         ON CAST(pc.ProductCategoryKey AS INT) = CAST(sc.ProductCategoryKey AS INT)
),
sd AS (
    SELECT CAST(s.OrderDate AS DATE)                                   AS OrderDate,
           DATEFROMPARTS(YEAR(CAST(s.OrderDate AS DATE)),
                         MONTH(CAST(s.OrderDate AS DATE)), 1)          AS OrderMonth,
           s.OrderNumber                                               AS OrderNumber,
           CAST(s.CustomerKey AS INT)                                  AS CustomerKey,
           pr.ProductKey                                               AS ProductKey,
           pr.ProductName                                              AS ProductName,
           pr.SubcategoryName                                          AS SubcategoryName,
           pr.CategoryName                                             AS CategoryName,
           t.Country                                                   AS Country,
           t.Continent                                                 AS Continent,
           CAST(s.OrderQuantity AS INT)                                AS OrderQuantity,
           CAST(s.OrderQuantity AS INT) * pr.ProductPrice              AS Revenue,
           CAST(s.OrderQuantity AS INT) * pr.ProductCost               AS Cost,
           CAST(s.OrderQuantity AS INT) * (pr.ProductPrice - pr.ProductCost) AS Profit
    FROM (
        SELECT OrderDate, OrderNumber, ProductKey, CustomerKey, TerritoryKey, OrderQuantity FROM dbo.AdventureWorks_Sales_Data_2020
        UNION ALL
        SELECT OrderDate, OrderNumber, ProductKey, CustomerKey, TerritoryKey, OrderQuantity FROM dbo.AdventureWorks_Sales_Data_2021
        UNION ALL
        SELECT OrderDate, OrderNumber, ProductKey, CustomerKey, TerritoryKey, OrderQuantity FROM dbo.AdventureWorks_Sales_Data_2022
    ) s
    JOIN prod pr ON pr.ProductKey = CAST(s.ProductKey AS INT)
    JOIN dbo.AdventureWorks_Territory_Lookup t
         ON CAST(t.SalesTerritoryKey AS INT) = CAST(s.TerritoryKey AS INT)
),
customers AS (
    SELECT TRY_CAST(CustomerKey AS INT)  AS CustomerKey,
           Prefix, FirstName, LastName,
           TRY_CAST(AnnualIncome AS INT) AS AnnualIncome,
           Occupation
    FROM dbo.AdventureWorks_Customer_Lookup
    WHERE TRY_CAST(CustomerKey AS INT) IS NOT NULL
)
SELECT
    cu.Occupation,
    COUNT(DISTINCT v.OrderNumber) AS Orders
FROM sd v
JOIN customers cu ON cu.CustomerKey = v.CustomerKey
GROUP BY cu.Occupation
ORDER BY Orders DESC;

-- QUESTION 15a
-- Who are the 100 customers with the most orders, and how much revenue has
-- each of them generated?
WITH
prod AS (
    SELECT CAST(p.ProductKey AS INT)               AS ProductKey,
           p.ProductName                           AS ProductName,
           sc.SubcategoryName                      AS SubcategoryName,
           pc.CategoryName                         AS CategoryName,
           CAST(p.ProductPrice AS DECIMAL(10,4))   AS ProductPrice,
           CAST(p.ProductCost  AS DECIMAL(10,4))   AS ProductCost
    FROM dbo.AdventureWorks_Product_Lookup p
    JOIN dbo.AdventureWorks_Product_Subcategories_Lookup sc
         ON CAST(sc.ProductSubcategoryKey AS INT) = CAST(p.ProductSubcategoryKey AS INT)
    JOIN dbo.AdventureWorks_Product_Categories_Lookup pc
         ON CAST(pc.ProductCategoryKey AS INT) = CAST(sc.ProductCategoryKey AS INT)
),
sd AS (
    SELECT CAST(s.OrderDate AS DATE)                                   AS OrderDate,
           DATEFROMPARTS(YEAR(CAST(s.OrderDate AS DATE)),
                         MONTH(CAST(s.OrderDate AS DATE)), 1)          AS OrderMonth,
           s.OrderNumber                                               AS OrderNumber,
           CAST(s.CustomerKey AS INT)                                  AS CustomerKey,
           pr.ProductKey                                               AS ProductKey,
           pr.ProductName                                              AS ProductName,
           pr.SubcategoryName                                          AS SubcategoryName,
           pr.CategoryName                                             AS CategoryName,
           t.Country                                                   AS Country,
           t.Continent                                                 AS Continent,
           CAST(s.OrderQuantity AS INT)                                AS OrderQuantity,
           CAST(s.OrderQuantity AS INT) * pr.ProductPrice              AS Revenue,
           CAST(s.OrderQuantity AS INT) * pr.ProductCost               AS Cost,
           CAST(s.OrderQuantity AS INT) * (pr.ProductPrice - pr.ProductCost) AS Profit
    FROM (
        SELECT OrderDate, OrderNumber, ProductKey, CustomerKey, TerritoryKey, OrderQuantity FROM dbo.AdventureWorks_Sales_Data_2020
        UNION ALL
        SELECT OrderDate, OrderNumber, ProductKey, CustomerKey, TerritoryKey, OrderQuantity FROM dbo.AdventureWorks_Sales_Data_2021
        UNION ALL
        SELECT OrderDate, OrderNumber, ProductKey, CustomerKey, TerritoryKey, OrderQuantity FROM dbo.AdventureWorks_Sales_Data_2022
    ) s
    JOIN prod pr ON pr.ProductKey = CAST(s.ProductKey AS INT)
    JOIN dbo.AdventureWorks_Territory_Lookup t
         ON CAST(t.SalesTerritoryKey AS INT) = CAST(s.TerritoryKey AS INT)
),
customers AS (
    SELECT TRY_CAST(CustomerKey AS INT)  AS CustomerKey,
           Prefix, FirstName, LastName,
           TRY_CAST(AnnualIncome AS INT) AS AnnualIncome,
           Occupation
    FROM dbo.AdventureWorks_Customer_Lookup
    WHERE TRY_CAST(CustomerKey AS INT) IS NOT NULL
),
cust AS (
    SELECT CustomerKey,
           COUNT(DISTINCT OrderNumber) AS Orders,
           SUM(Revenue)                AS Revenue
    FROM sd
    GROUP BY CustomerKey
),
ranked AS (
    SELECT CustomerKey, Orders, Revenue,
           RANK() OVER (ORDER BY Orders DESC) AS RankByOrders
    FROM cust
)
SELECT
    r.CustomerKey,
    CONCAT(cu.Prefix, ' ', cu.FirstName, ' ', cu.LastName) AS CustomerName,
    r.Orders,
    CAST(r.Revenue AS DECIMAL(12,1))                       AS Revenue
FROM ranked r
JOIN customers cu ON cu.CustomerKey = r.CustomerKey
WHERE r.RankByOrders <= 100
ORDER BY r.Orders DESC, r.CustomerKey;

-- QUESTION 15b
-- What is the total number of orders and revenue of those same top customers?
WITH
prod AS (
    SELECT CAST(p.ProductKey AS INT)               AS ProductKey,
           p.ProductName                           AS ProductName,
           sc.SubcategoryName                      AS SubcategoryName,
           pc.CategoryName                         AS CategoryName,
           CAST(p.ProductPrice AS DECIMAL(10,4))   AS ProductPrice,
           CAST(p.ProductCost  AS DECIMAL(10,4))   AS ProductCost
    FROM dbo.AdventureWorks_Product_Lookup p
    JOIN dbo.AdventureWorks_Product_Subcategories_Lookup sc
         ON CAST(sc.ProductSubcategoryKey AS INT) = CAST(p.ProductSubcategoryKey AS INT)
    JOIN dbo.AdventureWorks_Product_Categories_Lookup pc
         ON CAST(pc.ProductCategoryKey AS INT) = CAST(sc.ProductCategoryKey AS INT)
),
sd AS (
    SELECT CAST(s.OrderDate AS DATE)                                   AS OrderDate,
           DATEFROMPARTS(YEAR(CAST(s.OrderDate AS DATE)),
                         MONTH(CAST(s.OrderDate AS DATE)), 1)          AS OrderMonth,
           s.OrderNumber                                               AS OrderNumber,
           CAST(s.CustomerKey AS INT)                                  AS CustomerKey,
           pr.ProductKey                                               AS ProductKey,
           pr.ProductName                                              AS ProductName,
           pr.SubcategoryName                                          AS SubcategoryName,
           pr.CategoryName                                             AS CategoryName,
           t.Country                                                   AS Country,
           t.Continent                                                 AS Continent,
           CAST(s.OrderQuantity AS INT)                                AS OrderQuantity,
           CAST(s.OrderQuantity AS INT) * pr.ProductPrice              AS Revenue,
           CAST(s.OrderQuantity AS INT) * pr.ProductCost               AS Cost,
           CAST(s.OrderQuantity AS INT) * (pr.ProductPrice - pr.ProductCost) AS Profit
    FROM (
        SELECT OrderDate, OrderNumber, ProductKey, CustomerKey, TerritoryKey, OrderQuantity FROM dbo.AdventureWorks_Sales_Data_2020
        UNION ALL
        SELECT OrderDate, OrderNumber, ProductKey, CustomerKey, TerritoryKey, OrderQuantity FROM dbo.AdventureWorks_Sales_Data_2021
        UNION ALL
        SELECT OrderDate, OrderNumber, ProductKey, CustomerKey, TerritoryKey, OrderQuantity FROM dbo.AdventureWorks_Sales_Data_2022
    ) s
    JOIN prod pr ON pr.ProductKey = CAST(s.ProductKey AS INT)
    JOIN dbo.AdventureWorks_Territory_Lookup t
         ON CAST(t.SalesTerritoryKey AS INT) = CAST(s.TerritoryKey AS INT)
),
cust AS (
    SELECT CustomerKey,
           COUNT(DISTINCT OrderNumber) AS Orders,
           SUM(Revenue)                AS Revenue
    FROM sd
    GROUP BY CustomerKey
),
ranked AS (
    SELECT CustomerKey, Orders, Revenue,
           RANK() OVER (ORDER BY Orders DESC) AS RankByOrders
    FROM cust
)
SELECT
    COUNT(*)                                  AS CustomersInTable,
    SUM(Orders)                               AS TotalOrders,
    CAST(SUM(Revenue) AS DECIMAL(12,1))       AS TotalRevenue
FROM ranked
WHERE RankByOrders <= 100;

-- QUESTION 16
-- Who is the top customer by revenue, and how many orders and how much
-- revenue do they have?
WITH
prod AS (
    SELECT CAST(p.ProductKey AS INT)               AS ProductKey,
           p.ProductName                           AS ProductName,
           sc.SubcategoryName                      AS SubcategoryName,
           pc.CategoryName                         AS CategoryName,
           CAST(p.ProductPrice AS DECIMAL(10,4))   AS ProductPrice,
           CAST(p.ProductCost  AS DECIMAL(10,4))   AS ProductCost
    FROM dbo.AdventureWorks_Product_Lookup p
    JOIN dbo.AdventureWorks_Product_Subcategories_Lookup sc
         ON CAST(sc.ProductSubcategoryKey AS INT) = CAST(p.ProductSubcategoryKey AS INT)
    JOIN dbo.AdventureWorks_Product_Categories_Lookup pc
         ON CAST(pc.ProductCategoryKey AS INT) = CAST(sc.ProductCategoryKey AS INT)
),
sd AS (
    SELECT CAST(s.OrderDate AS DATE)                                   AS OrderDate,
           DATEFROMPARTS(YEAR(CAST(s.OrderDate AS DATE)),
                         MONTH(CAST(s.OrderDate AS DATE)), 1)          AS OrderMonth,
           s.OrderNumber                                               AS OrderNumber,
           CAST(s.CustomerKey AS INT)                                  AS CustomerKey,
           pr.ProductKey                                               AS ProductKey,
           pr.ProductName                                              AS ProductName,
           pr.SubcategoryName                                          AS SubcategoryName,
           pr.CategoryName                                             AS CategoryName,
           t.Country                                                   AS Country,
           t.Continent                                                 AS Continent,
           CAST(s.OrderQuantity AS INT)                                AS OrderQuantity,
           CAST(s.OrderQuantity AS INT) * pr.ProductPrice              AS Revenue,
           CAST(s.OrderQuantity AS INT) * pr.ProductCost               AS Cost,
           CAST(s.OrderQuantity AS INT) * (pr.ProductPrice - pr.ProductCost) AS Profit
    FROM (
        SELECT OrderDate, OrderNumber, ProductKey, CustomerKey, TerritoryKey, OrderQuantity FROM dbo.AdventureWorks_Sales_Data_2020
        UNION ALL
        SELECT OrderDate, OrderNumber, ProductKey, CustomerKey, TerritoryKey, OrderQuantity FROM dbo.AdventureWorks_Sales_Data_2021
        UNION ALL
        SELECT OrderDate, OrderNumber, ProductKey, CustomerKey, TerritoryKey, OrderQuantity FROM dbo.AdventureWorks_Sales_Data_2022
    ) s
    JOIN prod pr ON pr.ProductKey = CAST(s.ProductKey AS INT)
    JOIN dbo.AdventureWorks_Territory_Lookup t
         ON CAST(t.SalesTerritoryKey AS INT) = CAST(s.TerritoryKey AS INT)
),
customers AS (
    SELECT TRY_CAST(CustomerKey AS INT)  AS CustomerKey,
           Prefix, FirstName, LastName,
           TRY_CAST(AnnualIncome AS INT) AS AnnualIncome,
           Occupation
    FROM dbo.AdventureWorks_Customer_Lookup
    WHERE TRY_CAST(CustomerKey AS INT) IS NOT NULL
)
SELECT TOP 1
    CONCAT(cu.Prefix, ' ', cu.FirstName, ' ', cu.LastName) AS CustomerName,
    COUNT(DISTINCT v.OrderNumber)                          AS Orders,
    CAST(SUM(v.Revenue) AS DECIMAL(12,1))                  AS Revenue
FROM sd v
JOIN customers cu ON cu.CustomerKey = v.CustomerKey
GROUP BY cu.CustomerKey, cu.Prefix, cu.FirstName, cu.LastName
ORDER BY SUM(v.Revenue) DESC;

