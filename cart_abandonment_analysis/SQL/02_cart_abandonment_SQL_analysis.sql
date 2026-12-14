-- =====================================================
-- PROJECT: CART ABANDONMENT PATTERN ANALYSIS
-- PHASE 2: SQL DATA ANALYSIS
-- DATABASE: cart_abandonment_analysis
--
-- PROJECT OBJECTIVE:
-- To analyse customer checkout behaviour and identify
-- major cart abandonment patterns.
--
-- TOOLS USED:
-- MySQL Workbench
--
-- DATASET:
-- Simulated e-commerce shopping session data
--
-- =====================================================
-- SELECT PROJECT DATABASE

USE cart_abandonment_analysis;
CREATE DATABASE cart_abandonment_analysis;
USE cart_abandonment_analysis;
SHOW TABLES;
SELECT COUNT(*) FROM cart_sessions;
SELECT COUNT(*) FROM checkout_event_log;
SELECT COUNT(*) AS Total_Sessions FROM cart_sessions;
-- =====================================================
-- ANALYSIS 1: OVERALL PURCHASE AND CART ABANDONMENT
-- OBJECTIVE:
-- Calculate total sessions, completed purchases,
-- abandoned sessions, abandonment rate and conversion rate.
-- =====================================================
SELECT COUNT(*) AS Completed_Purchases FROM cart_sessions WHERE purchase_completed = 1;
SELECT DISTINCT purchase_completed FROM cart_sessions;
SELECT COUNT(*) AS Completed_Purchases FROM cart_sessions WHERE purchase_completed = TRUE;
SELECT
    purchase_completed,
    COUNT(*) AS Total
FROM cart_sessions
GROUP BY purchase_completed;
SELECT
    purchase_completed,
    ROUND(
        COUNT(*) * 100.0 / (SELECT COUNT(*) FROM cart_sessions),
        2
    ) AS Percentage
FROM cart_sessions
GROUP BY purchase_completed;
SELECT SUM(purchase_completed) AS Completed_Purchases FROM cart_sessions;
DESCRIBE cart_sessions;
SELECT
    COUNT(*) AS Completed_Purchases
FROM cart_sessions
WHERE LOWER(TRIM(purchase_completed)) = 'true';
SELECT
    COUNT(*) AS Abandoned_Sessions
FROM cart_sessions
WHERE LOWER(TRIM(abandoned)) = 'true';
SELECT
    COUNT(*) AS Total_Sessions,
    SUM(CASE
        WHEN LOWER(TRIM(abandoned)) = 'true'
        THEN 1 ELSE 0
    END) AS Abandoned_Sessions,
    ROUND(
        SUM(CASE
            WHEN LOWER(TRIM(abandoned)) = 'true'
            THEN 1 ELSE 0
        END) * 100.0 / COUNT(*), 2
    ) AS Abandonment_Rate
FROM cart_sessions;
SELECT
    COUNT(*) AS Total_Sessions,
    SUM(CASE
        WHEN LOWER(TRIM(purchase_completed)) = 'true'
        THEN 1 ELSE 0
    END) AS Completed_Purchases,
    ROUND(
        SUM(CASE
            WHEN LOWER(TRIM(purchase_completed)) = 'true'
            THEN 1 ELSE 0
        END) * 100.0 / COUNT(*), 2
    ) AS Conversion_Rate
FROM cart_sessions;
-- =====================================================
-- ANALYSIS 2: CHECKOUT FUNNEL ANALYSIS
-- OBJECTIVE:
-- Identify the number of customers reaching each
-- checkout stage and calculate customer drop-off.
--
-- STAGES:
-- 1. Cart Viewed
-- 2. Checkout Started
-- 3. Shipping Entered
-- 4. Payment Entered
-- 5. Order Placed
-- =====================================================
SELECT
    event_name,
    COUNT(DISTINCT session_id) AS Total_Customers
FROM checkout_event_log
GROUP BY event_name
ORDER BY
    CASE event_name
        WHEN 'cart_viewed' THEN 1
        WHEN 'checkout_started' THEN 2
        WHEN 'shipping_entered' THEN 3
        WHEN 'payment_entered' THEN 4
        WHEN 'order_placed' THEN 5
    END;     
      # calculate funnel drop off rate
   WITH funnel AS (
    SELECT
        event_name,
        COUNT(DISTINCT session_id) AS customers
    FROM checkout_event_log
    GROUP BY event_name
),
ordered_funnel AS (
    SELECT
        event_name,
        customers,
        LAG(customers) OVER (
            ORDER BY CASE event_name
                WHEN 'cart_viewed' THEN 1
                WHEN 'checkout_started' THEN 2
                WHEN 'shipping_entered' THEN 3
                WHEN 'payment_entered' THEN 4
                WHEN 'order_placed' THEN 5
            END
        ) AS previous_customers
    FROM funnel
)
SELECT
    event_name AS Checkout_Stage,
    customers AS Customers,
    previous_customers - customers AS Customers_Lost,
    ROUND(
        (previous_customers - customers) * 100.0 /
        previous_customers, 2
    ) AS Dropoff_Rate_Percentage
FROM ordered_funnel;   
-- =====================================================
-- ANALYSIS 3: DEVICE-WISE CART ABANDONMENT
-- OBJECTIVE:
-- Analyse shopping sessions across different devices
-- and identify which device has the highest
-- cart abandonment rate.
--
-- DEVICES:
-- 1. Mobile
-- 2. Desktop
-- 3. Tablet
-- =====================================================
SELECT
    device_type,
    COUNT(*) AS Total_Sessions,
    SUM(
        CASE
            WHEN LOWER(TRIM(abandoned)) = 'true'
            THEN 1 ELSE 0
        END
    ) AS Abandoned_Sessions,
    SUM(
        CASE
            WHEN LOWER(TRIM(purchase_completed)) = 'true'
            THEN 1 ELSE 0
        END
    ) AS Completed_Purchases,
    ROUND(
        SUM(
            CASE
                WHEN LOWER(TRIM(abandoned)) = 'true'
                THEN 1 ELSE 0
            END
        ) * 100.0 / COUNT(*), 2
    ) AS Abandonment_Rate
FROM cart_sessions
GROUP BY device_type
ORDER BY Abandonment_Rate DESC;  
-- =====================================================
-- ANALYSIS 4: PRODUCT CATEGORY-WISE CART ABANDONMENT
-- OBJECTIVE:
-- Analyse cart abandonment across different product
-- categories and identify the category with the
-- highest abandonment rate.
--
-- CATEGORIES:
-- 1. Beauty
-- 2. Books
-- 3. Electronics
-- 4. Fashion
-- 5. Home & Kitchen
-- 6. Sports
-- =====================================================
SELECT product_category, COUNT(*) AS Total_Sessions,
  SUM( CASE WHEN LOWER(TRIM(abandoned)) = 'true'
   THEN 1 ELSE 0
 END
 ) AS Abandoned_Sessions,
 ROUND(
    SUM(
        CASE
           WHEN LOWER(TRIM(abandoned)) = 'true'
           THEN 1 ELSE 0 
        END
 ) * 100.0 / COUNT(*), 2
 ) AS Abandonment_Rate
 FROM cart_sessions
 GROUP BY product_category
 ORDER BY Abandonment_Rate DESC;
-- =====================================================
-- ANALYSIS 5: TIME-OF-DAY CART ABANDONMENT
-- OBJECTIVE:
-- Analyse customer shopping sessions across different
-- times of the day and identify abandonment patterns.
--
-- TIME PERIODS:
-- 1. Night
-- 2. Morning
-- 3. Afternoon
-- 4. Evening
-- =====================================================
 SELECT
    CASE
        WHEN HOUR(STR_TO_DATE(session_start, '%Y-%m-%d %H:%i:%s')) < 6
            THEN 'Night'
        WHEN HOUR(STR_TO_DATE(session_start, '%Y-%m-%d %H:%i:%s')) < 12
            THEN 'Morning'
        WHEN HOUR(STR_TO_DATE(session_start, '%Y-%m-%d %H:%i:%s')) < 18
            THEN 'Afternoon'
        ELSE 'Evening'
    END AS Time_Period,

    COUNT(*) AS Total_Sessions,

    SUM(
        CASE
            WHEN LOWER(TRIM(abandoned)) = 'true'
            THEN 1 ELSE 0
        END
    ) AS Abandoned_Sessions,

    ROUND(
        SUM(
            CASE
                WHEN LOWER(TRIM(abandoned)) = 'true'
                THEN 1 ELSE 0
            END
        ) * 100.0 / COUNT(*), 2
    ) AS Abandonment_Rate

FROM cart_sessions
GROUP BY Time_Period
ORDER BY FIELD(Time_Period, 'Night', 'Morning', 'Afternoon', 'Evening');
-- =====================================================
-- ANALYSIS 6: HIGHEST CHECKOUT DROP-OFF STAGE
-- OBJECTIVE:
-- Identify the checkout stage where the maximum
-- number of customers are lost.
--
-- BUSINESS PURPOSE:
-- Highlight the checkout stage that should be
-- prioritised for further investigation.
-- =====================================================
WITH funnel AS (
    SELECT
        event_name,
        COUNT(DISTINCT session_id) AS customers
    FROM checkout_event_log
    GROUP BY event_name
),
ordered_funnel AS (
    SELECT
        event_name,
        customers,
        LAG(customers) OVER (
            ORDER BY CASE event_name
                WHEN 'cart_viewed' THEN 1
                WHEN 'checkout_started' THEN 2
                WHEN 'shipping_entered' THEN 3
                WHEN 'payment_entered' THEN 4
                WHEN 'order_placed' THEN 5
            END
        ) AS previous_customers
    FROM funnel
)
SELECT
    event_name AS Checkout_Stage,
    previous_customers - customers AS Customers_Lost,
    ROUND(
        (previous_customers - customers) * 100.0 /
        previous_customers, 2
    ) AS Dropoff_Rate
FROM ordered_funnel
WHERE previous_customers IS NOT NULL
ORDER BY Customers_Lost DESC
LIMIT 1;