SHOW DATABASES;
CREATE DATABASE ecomm;
USE ecomm;
SELECT ChurnStatus, COUNT(*) FROM customer_churn GROUP BY ChurnStatus;
-- Step 1: Create and Use Database
CREATE DATABASE IF NOT EXISTS ecomm;
USE ecomm;

-- Step 2: (Assume customer_churn table already created and populated from E-Commerce Customer churn db.sql)

-- Step 3: Data Cleaning & Transformation

-- Remove outliers
DELETE FROM customer_churn WHERE WarehouseToHome > 100;

-- Replace inconsistent values
UPDATE customer_churn SET PreferredLoginDevice = 'Mobile Phone' WHERE PreferredLoginDevice = 'Phone';
UPDATE customer_churn SET PreferredOrderCat = 'Mobile Phone' WHERE PreferredOrderCat = 'Mobile';
UPDATE customer_churn SET PreferredPaymentMode = 'Cash on Delivery' WHERE PreferredPaymentMode = 'COD';
UPDATE customer_churn SET PreferredPaymentMode = 'Credit Card' WHERE PreferredPaymentMode = 'CC';

-- Rename columns
ALTER TABLE customer_churn CHANGE PreferedOrderCat PreferredOrderCat VARCHAR(255);
ALTER TABLE customer_churn CHANGE HourSpendOnApp HoursSpentOnApp INT;

-- Add derived columns
ALTER TABLE customer_churn ADD ComplaintReceived VARCHAR(10);
UPDATE customer_churn SET ComplaintReceived = CASE WHEN Complain = 1 THEN 'Yes' ELSE 'No' END;
ALTER TABLE customer_churn ADD ChurnStatus VARCHAR(10);
UPDATE customer_churn SET ChurnStatus = CASE WHEN Churn = 1 THEN 'Churned' ELSE 'Active' END;

-- Drop original churn and complain columns
ALTER TABLE customer_churn DROP COLUMN Churn;
ALTER TABLE customer_churn DROP COLUMN Complain;

-- Query 1
SELECT ChurnStatus, COUNT(*) AS CustomerCount FROM customer_churn GROUP BY ChurnStatus;

-- Query 2
SELECT ROUND(AVG(Tenure), 2) AS AvgTenure, ROUND(SUM(CashbackAmount), 2) AS TotalCashback FROM customer_churn WHERE ChurnStatus = 'Churned';

-- Query 3
SELECT ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM customer_churn WHERE ChurnStatus = 'Churned'), 2) AS ComplaintPercentage
FROM customer_churn
WHERE ChurnStatus = 'Churned' AND ComplaintReceived = 'Yes';

ALTER TABLE customer_churn ADD ChurnStatus VARCHAR(10);


-- Query 4
SELECT CityTier, COUNT(*) AS ChurnedCount
FROM customer_churn
WHERE ChurnStatus = 'Churned' AND PreferredOrderCat = 'Laptop & Accessory'
GROUP BY CityTier
ORDER BY ChurnedCount DESC
LIMIT 1;

-- Query 5
SELECT PreferredPaymentMode, COUNT(*) AS Count
FROM customer_churn
WHERE ChurnStatus = 'Active'
GROUP BY PreferredPaymentMode
ORDER BY Count DESC
LIMIT 1;

-- Query 6
SELECT ROUND(SUM(OrderAmountHikeFromlastYear), 2) AS TotalHike
FROM customer_churn
WHERE MaritalStatus = 'Single' AND PreferredOrderCat = 'Mobile Phone';

-- Query 7
SELECT ROUND(AVG(NumberOfDeviceRegistered), 2) AS AvgDevices
FROM customer_churn
WHERE PreferredPaymentMode = 'UPI';

-- Query 8
SELECT CityTier, COUNT(*) AS TotalCustomers
FROM customer_churn
GROUP BY CityTier
ORDER BY TotalCustomers DESC
LIMIT 1;

-- Query 9
SELECT Gender, SUM(CouponUsed) AS TotalCouponsUsed
FROM customer_churn
GROUP BY Gender
ORDER BY TotalCouponsUsed DESC
LIMIT 1;

-- Query 10
SELECT PreferredOrderCat, COUNT(*) AS CustomerCount, MAX(HoursSpentOnApp) AS MaxHours
FROM customer_churn
GROUP BY PreferredOrderCat;

-- Query 11
SELECT SUM(OrderCount) AS TotalOrderCount
FROM customer_churn
WHERE PreferredPaymentMode = 'Credit Card' AND SatisfactionScore = (SELECT MAX(SatisfactionScore) FROM customer_churn);

-- Query 12
SELECT ROUND(AVG(SatisfactionScore), 2) AS AvgSatisfactionScore
FROM customer_churn
WHERE ComplaintReceived = 'Yes';

-- Query 13
SELECT PreferredOrderCat, COUNT(*) AS CustomerCount
FROM customer_churn
WHERE CouponUsed > 5
GROUP BY PreferredOrderCat
ORDER BY CustomerCount DESC;

-- Query 14
SELECT PreferredOrderCat, ROUND(AVG(CashbackAmount), 2) AS AvgCashback
FROM customer_churn
GROUP BY PreferredOrderCat
ORDER BY AvgCashback DESC
LIMIT 3;

-- Query 15
SELECT PreferredPaymentMode, COUNT(*) AS CustomerCount
FROM customer_churn
WHERE Tenure = 10 AND OrderCount > 500
GROUP BY PreferredPaymentMode;

-- Query 16
SELECT 
  CASE 
    WHEN WarehouseToHome <= 5 THEN 'Very Close Distance'
    WHEN WarehouseToHome <= 10 THEN 'Close Distance'
    WHEN WarehouseToHome <= 15 THEN 'Moderate Distance'
    ELSE 'Far Distance'
  END AS DistanceCategory,
  ChurnStatus,
  COUNT(*) AS CustomerCount
FROM customer_churn
GROUP BY DistanceCategory, ChurnStatus
ORDER BY DistanceCategory, ChurnStatus;

-- Query 17
SELECT CustomerID, MaritalStatus, CityTier, OrderCount
FROM customer_churn
WHERE MaritalStatus = 'Married'
  AND CityTier = 1
  AND OrderCount > (SELECT AVG(OrderCount) FROM customer_churn);

-- Customer Returns Table
CREATE TABLE customer_returns (
  ReturnID INT PRIMARY KEY,
  CustomerID INT,
  ReturnDate DATE,
  RefundAmount DECIMAL(10,2)
);

INSERT INTO customer_returns (ReturnID, CustomerID, ReturnDate, RefundAmount) VALUES
(1001, 50022, '2023-01-01', 2130),
(1002, 50316, '2023-01-23', 2000),
(1003, 51099, '2023-02-14', 2290),
(1004, 52321, '2023-03-08', 2510),
(1005, 52928, '2023-03-20', 3000),
(1006, 53749, '2023-04-17', 1740),
(1007, 54206, '2023-04-21', 3250),
(1008, 54838, '2023-04-30', 1990);


SELECT 
  cr.*, 
  cc.PreferredPaymentMode, cc.Tenure, cc.SatisfactionScore, cc.ChurnStatus, cc.ComplaintReceived
FROM customer_returns cr
JOIN customer_churn cc ON cr.CustomerID = cc.CustomerID
WHERE cc.ChurnStatus = 'Churned' AND cc.ComplaintReceived = 'Yes';
