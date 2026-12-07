-- 1. Product Overview

-- 1.1 Products with an associated subcategory

SELECT
p.ProductID AS product_id,
p.Name AS product_name,
p.ProductNumber AS product_number,
p.Size AS product_size,
p.Color AS product_color,
p.ProductSubcategoryID AS product_subcategory_id,
ps.Name AS product_subcategory_name
FROM adventureworks2022.Product AS p
INNER JOIN adventureworks2022.ProductSubcategory AS ps
ON p.ProductSubcategoryID = ps.ProductSubcategoryID
ORDER BY product_subcategory_name;

-- 1.2 Add product category

SELECT
    p.ProductID AS product_id,
    p.Name AS product_name,
    p.ProductNumber AS product_number,
    p.Size AS product_size,
    p.Color AS product_color,
    p.ProductSubcategoryID AS product_subcategory_id,
    ps.Name AS product_subcategory_name,
    pc.Name AS product_category_name
FROM adventureworks2022.Product AS p
INNER JOIN adventureworks2022.ProductSubcategory AS ps
    ON p.ProductSubcategoryID = ps.ProductSubcategoryID
INNER JOIN adventureworks2022.ProductCategory AS pc
    ON ps.ProductCategoryID = pc.ProductCategoryID
ORDER BY product_category_name;

-- 1.3 Active bikes costing more than $2,000

SELECT
    p.ProductID AS product_id,
    p.Name AS product_name,
    p.ProductNumber AS product_number,
    p.Size AS product_size,
    p.Color AS product_color,
    p.ProductSubcategoryID AS product_subcategory_id,
    ps.Name AS product_subcategory_name,
    pc.Name AS product_category_name,
    p.ListPrice AS list_price
FROM adventureworks2022.Product AS p
INNER JOIN adventureworks2022.ProductSubcategory AS ps
    ON p.ProductSubcategoryID = ps.ProductSubcategoryID
INNER JOIN adventureworks2022.ProductCategory AS pc
    ON ps.ProductCategoryID = pc.ProductCategoryID
WHERE p.ListPrice > 2000
    AND p.SellEndDate IS NULL
    AND pc.Name = 'Bikes'
ORDER BY list_price DESC;

-- 2. Work-order review------------------------------------------------------

-- 2.1 January 2025 summary by location

SELECT
    wor.LocationID AS location_id,
    COUNT(DISTINCT wor.WorkOrderID) AS no_work_orders,
    COUNT(DISTINCT wor.ProductID) AS no_unique_products,
    SUM(wor.ActualCost) AS actual_cost
FROM adventureworks2022.WorkOrderRouting AS wor
WHERE wor.ActualStartDate >= '2025-01-01'
    AND wor.ActualStartDate < '2025-02-01'
GROUP BY wor.LocationID
ORDER BY no_work_orders DESC;

-- 2.2 Add location name and average duration

SELECT
    wor.LocationID AS location_id,
    l.Name AS location_name,
    COUNT(DISTINCT wor.WorkOrderID) AS no_work_orders,
    COUNT(DISTINCT wor.ProductID) AS no_unique_products,
    SUM(wor.ActualCost) AS actual_cost,
    ROUND(
        AVG(
            CAST(
                DATEDIFF(DAY, wor.ActualStartDate, wor.ActualEndDate)
                AS FLOAT
            )
        ),
        2
    ) AS avg_days_diff
FROM adventureworks2022.WorkOrderRouting AS wor
INNER JOIN adventureworks2022.Location AS l
    ON wor.LocationID = l.LocationID
WHERE wor.ActualStartDate >= '2025-01-01'
    AND wor.ActualStartDate < '2025-02-01'
GROUP BY
    wor.LocationID,
    l.Name
ORDER BY no_work_orders DESC;

-- 2.3 Work orders with total actual cost above $300

SELECT
    wor.WorkOrderID AS work_order_id,
    SUM(wor.ActualCost) AS actual_cost
FROM adventureworks2022.WorkOrderRouting AS wor
WHERE wor.ActualStartDate >= '2025-01-01'
    AND wor.ActualStartDate < '2025-02-01'
GROUP BY wor.WorkOrderID
HAVING SUM(wor.ActualCost) > 300
ORDER BY work_order_id;

-- 3. Query validation-----------------------------------------

-- 3.1 Corrected special-offer query

SELECT
    sales_detail.SalesOrderID,
    sales_detail.OrderQty,
    sales_detail.UnitPrice,
    sales_detail.LineTotal,
    sales_detail.ProductID,
    sales_detail.SpecialOfferID,
    spec_offer_product.ModifiedDate,
    spec_offer.Category,
    spec_offer.Description
FROM adventureworks2022.SalesOrderDetail AS sales_detail
LEFT JOIN adventureworks2022.SpecialOfferProduct AS spec_offer_product
    ON sales_detail.ProductID = spec_offer_product.ProductID
    AND sales_detail.SpecialOfferID = spec_offer_product.SpecialOfferID
LEFT JOIN adventureworks2022.SpecialOffer AS spec_offer
    ON sales_detail.SpecialOfferID = spec_offer.SpecialOfferID
ORDER BY sales_detail.LineTotal DESC;

-- 3.2 Corrected vendor query

SELECT
    v.BusinessEntityID AS vendor_id,
    bec.PersonID AS person_id,
    bec.ContactTypeID AS contact_type_id,
    v.Name AS vendor_name,
    v.CreditRating AS credit_rating,
    v.ActiveFlag AS active_flag,
    bea.AddressID AS address_id,
    a.City AS city
FROM adventureworks2022.Vendor AS v
LEFT JOIN adventureworks2022.BusinessEntityContact AS bec
    ON v.BusinessEntityID = bec.BusinessEntityID
LEFT JOIN adventureworks2022.BusinessEntityAddress AS bea
    ON v.BusinessEntityID = bea.BusinessEntityID
LEFT JOIN adventureworks2022.Address AS a
    ON bea.AddressID = a.AddressID;
