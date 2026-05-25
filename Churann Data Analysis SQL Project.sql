CREATE DATABASE ChurnAnalysis;
USE ChurnAnalysis;

CREATE TABLE CustomerSubscriptions (
    CustomerID INT,
    Age INT,
    Gender VARCHAR(20),
    SubscriptionType VARCHAR(50),
    MonthlyFee DECIMAL(10,2),
    JoinDate DATE,
    LastLoginDate DATE,
    TotalSessions INT,
    AvgSessionDuration INT,
    FeedbackScore DECIMAL(3,1),
    SupportTickets INT,
    Churned VARCHAR(10)
);

INSERT INTO CustomerSubscriptions 
(CustomerID, Age, Gender, SubscriptionType, MonthlyFee, JoinDate, LastLoginDate, TotalSessions, AvgSessionDuration, FeedbackScore, SupportTickets, Churned)
VALUES

(1001, 22, 'Male', 'Monthly', 999.00, '2025-01-10', '2026-05-20', 12, 45, 3.5, 2, 'Yes'),

(1002, 28, 'Female', 'Yearly', 8999.00, '2024-06-15', '2026-05-24', 85, 60, 4.8, 0, 'No'),

(1003, 35, 'Male', 'Quarterly', 2499.00, '2025-03-01', '2026-04-28', 30, 50, 4.0, 1, 'No'),

(1004, 19, 'Female', 'Monthly', 999.00, '2025-07-11', '2026-03-15', 8, 30, 2.9, 4, 'Yes'),

(1005, 42, 'Male', 'Yearly', 8999.00, '2023-11-21', '2026-05-25', 120, 70, 4.9, 0, 'No'),

(1006, 31, 'Female', 'Monthly', 999.00, '2025-08-18', '2026-04-01', 15, 40, 3.2, 3, 'Yes'),

(1007, 26, 'Male', 'Quarterly', 2499.00, '2024-12-10', '2026-05-10', 55, 55, 4.3, 1, 'No'),

(1008, 38, 'Female', 'Yearly', 8999.00, '2024-01-05', '2026-05-23', 95, 65, 4.7, 0, 'No'),

(1009, 24, 'Male', 'Monthly', 999.00, '2025-05-09', '2026-02-20', 10, 35, 2.5, 5, 'Yes'),

(1010, 45, 'Female', 'Quarterly', 2499.00, '2024-09-17', '2026-05-18', 70, 58, 4.5, 1, 'No');

SELECT * FROM CustomerSubscriptions LIMIT 10;

-- 1. Total Active vs Churned Customers (by SubscriptionType) -- 

SELECT
    SubscriptionType,

    SUM(CASE WHEN Churned = 'No' THEN 1 ELSE 0 END)
    AS ActiveCustomers,

    SUM(CASE WHEN Churned = 'Yes' THEN 1 ELSE 0 END)
    AS ChurnedCustomers

FROM CustomerSubscriptions

GROUP BY SubscriptionType;

-- 2. Average FeedbackScore by SubscriptionType and Gender -- 

SELECT
    SubscriptionType,
    Gender,

    ROUND(AVG(FeedbackScore),2)
    AS AvgFeedbackScore

FROM CustomerSubscriptions

GROUP BY SubscriptionType, Gender;

-- 3. Customers Who Attended < 5 Sessions AND Feedback < 5 --

SELECT
    CustomerID,
    TotalSessions,
    FeedbackScore

FROM CustomerSubscriptions

WHERE TotalSessions < 5
AND FeedbackScore < 5;

-- 4. Customers Who Haven't Logged In for Past 60 Days -- 

SELECT
    CustomerID,
    LastLoginDate,

    DATEDIFF(CURDATE(), LastLoginDate)
    AS DaysInactive

FROM CustomerSubscriptions

WHERE DATEDIFF(CURDATE(), LastLoginDate) > 60;

-- 5. Churn Rate by Subscription Type -- 

SELECT
    SubscriptionType,

    COUNT(*) AS TotalCustomers,

    SUM(CASE WHEN Churned='Yes' THEN 1 ELSE 0 END)
    AS ChurnedCustomers,

    ROUND(
        SUM(CASE WHEN Churned='Yes' THEN 1 ELSE 0 END)
        * 100.0 / COUNT(*),
    2)

    AS ChurnRatePercentage

FROM CustomerSubscriptions

GROUP BY SubscriptionType;

-- 6. Top 10 Customers with Longest Subscriptions -- 

SELECT
    CustomerID,
    JoinDate,

    DATEDIFF(CURDATE(), JoinDate)
    AS SubscriptionDays

FROM CustomerSubscriptions

ORDER BY SubscriptionDays DESC

LIMIT 10;

-- 7. Age Group-wise Churn Analysis -- 

SELECT

CASE

    WHEN Age BETWEEN 18 AND 25 THEN '18-25'

    WHEN Age BETWEEN 26 AND 35 THEN '26-35'

    WHEN Age BETWEEN 36 AND 45 THEN '36-45'

    ELSE '46+'

END AS AgeGroup,

COUNT(*) AS TotalCustomers,

SUM(CASE WHEN Churned='Yes' THEN 1 ELSE 0 END)
AS ChurnedCustomers,

ROUND(
    SUM(CASE WHEN Churned='Yes' THEN 1 ELSE 0 END)
    * 100.0 / COUNT(*),
2)

AS ChurnRate

FROM CustomerSubscriptions

GROUP BY AgeGroup;