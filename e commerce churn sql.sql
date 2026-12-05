SELECT
    ChurnStatus,
    COUNT(*) AS TotalCustomers
FROM customer_churn
GROUP BY ChurnStatus;
SELECT
    ROUND(AVG(CASE WHEN ChurnStatus = 'Churned'
        THEN Tenure END), 2) AS AvgTenureChurned,

    ROUND(SUM(CASE WHEN ChurnStatus = 'Churned'
        THEN CashbackAmount ELSE 0 END), 2) AS TotalCashbackChurned,

    ROUND(
        100.0 * SUM(CASE WHEN ChurnStatus = 'Churned'
                         AND ComplaintReceived = 'Yes'
                    THEN 1 ELSE 0 END)
        / NULLIF(SUM(CASE WHEN ChurnStatus = 'Churned'
                          THEN 1 ELSE 0 END), 0), 2
    ) AS PctChurnedWhoComplained
FROM customer_churn;
-- Q4: City tier with highest churned Laptop & Accessory customers
SELECT CityTier, COUNT(*) AS ChurnedCustomers
FROM customer_churn
WHERE ChurnStatus = 'Churned'
AND PreferredOrderCat = 'Laptop & Accessory'
GROUP BY CityTier
ORDER BY ChurnedCustomers DESC
LIMIT 1;

-- Q5: Most preferred payment mode among active customers
SELECT PreferredPaymentMode, COUNT(*) AS TotalCustomers
FROM customer_churn
WHERE ChurnStatus = 'Active'
GROUP BY PreferredPaymentMode
ORDER BY TotalCustomers DESC
LIMIT 1;
USE ecomm;

-- Q6: Total order amount hike for single customers preferring mobile phones
SELECT SUM(OrderAmountHikeFromlastYear) AS TotalOrderAmountHike
FROM customer_churn
WHERE MaritalStatus = 'Single'
AND PreferredOrderCat = 'Mobile Phone';

-- Q7: Average devices registered among UPI users
SELECT ROUND(AVG(NumberOfDeviceRegistered), 2) AS AvgDevices
FROM customer_churn
WHERE PreferredPaymentMode = 'UPI';

-- Q8: City tier with highest number of customers
SELECT CityTier, COUNT(*) AS TotalCustomers
FROM customer_churn
GROUP BY CityTier
ORDER BY TotalCustomers DESC
LIMIT 1;

-- Q9: Gender using the highest number of coupons
SELECT Gender, SUM(CouponUsed) AS TotalCoupons
FROM customer_churn
GROUP BY Gender
ORDER BY TotalCoupons DESC
LIMIT 1;
USE ecomm;

-- Q10: Customer count and maximum app hours by category
SELECT PreferredOrderCat,
       COUNT(*) AS TotalCustomers,
       MAX(HoursSpentOnApp) AS MaxAppHours
FROM customer_churn
GROUP BY PreferredOrderCat;

-- Q11: Total order count for Credit Card users with maximum satisfaction
SELECT SUM(OrderCount) AS TotalOrders
FROM customer_churn
WHERE PreferredPaymentMode = 'Credit Card'
AND SatisfactionScore = (
    SELECT MAX(SatisfactionScore)
    FROM customer_churn
);

-- Q12: Average satisfaction score of customers who complained
SELECT ROUND(AVG(SatisfactionScore), 2) AS AvgSatisfaction
FROM customer_churn
WHERE ComplaintReceived = 'Yes';

-- Q13: Preferred order category among customers using more than 5 coupons
SELECT PreferredOrderCat, COUNT(*) AS TotalCustomers
FROM customer_churn
WHERE CouponUsed > 5
GROUP BY PreferredOrderCat
ORDER BY TotalCustomers DESC
LIMIT 1;

-- Q14: Top 3 categories by average cashback
SELECT PreferredOrderCat,
       ROUND(AVG(CashbackAmount), 2) AS AvgCashback
FROM customer_churn
GROUP BY PreferredOrderCat
ORDER BY AvgCashback DESC
LIMIT 3;
USE ecomm;

-- Q15: Payment modes for customers with 10 months average tenure and >500 orders
SELECT PreferredPaymentMode, COUNT(*) AS TotalCustomers
FROM customer_churn
WHERE Tenure = 10
AND OrderCount > 500
GROUP BY PreferredPaymentMode;

-- Q16: Distance categories with churn breakdown
SELECT
    CASE
        WHEN WarehouseToHome <= 5 THEN 'Very Close'
        WHEN WarehouseToHome <= 10 THEN 'Close'
        WHEN WarehouseToHome <= 15 THEN 'Moderate'
        ELSE 'Far'
    END AS DistanceCategory,
    ChurnStatus,
    COUNT(*) AS TotalCustomers
FROM customer_churn
GROUP BY DistanceCategory, ChurnStatus
ORDER BY DistanceCategory;

-- Q17: Married, City Tier 1 customers with orders above overall average
SELECT CustomerID, OrderCount, MaritalStatus, CityTier
FROM customer_churn
WHERE MaritalStatus = 'Married'
AND CityTier = 1
AND OrderCount > (SELECT AVG(OrderCount) FROM customer_churn);

-- Q18: Create customer_returns table
CREATE TABLE customer_returns (
    ReturnID INT PRIMARY KEY,
    CustomerID INT,
    ReturnDate DATE,
    RefundAmount DECIMAL(10,2)
);

-- Insert the 8 assignment records
INSERT INTO customer_returns
(ReturnID, CustomerID, ReturnDate, RefundAmount)
VALUES
(1001, 50022, '2023-01-01', 2130),
(1002, 50316, '2023-01-15', 2000),
(1003, 51099, '2023-02-01', 2290),
(1004, 52321, '2023-02-15', 2510),
(1005, 52928, '2023-03-01', 3000),
(1006, 53749, '2023-03-15', 1740),
(1007, 54206, '2023-04-01', 3250),
(1008, 54838, '2023-04-30', 1990);

-- Display returned orders from churned customers who complained
SELECT r.*, c.ChurnStatus, c.ComplaintReceived
FROM customer_returns r
JOIN customer_churn c
ON r.CustomerID = c.CustomerID
WHERE c.ChurnStatus = 'Churned'
AND c.ComplaintReceived = 'Yes';
USE ecomm;

-- Check customer records
SELECT COUNT(*) AS TotalCustomers
FROM customer_churn;

-- Check return records
SELECT COUNT(*) AS TotalReturns
FROM customer_returns;

-- Check final table structure
DESCRIBE customer_churn;

-- Check missing values
SELECT
    SUM(Tenure IS NULL) AS MissingTenure,
    SUM(WarehouseToHome IS NULL) AS MissingWarehouse,
    SUM(HoursSpentOnApp IS NULL) AS MissingAppHours,
    SUM(OrderCount IS NULL) AS MissingOrderCount,
    SUM(CouponUsed IS NULL) AS MissingCoupon
FROM customer_churn;