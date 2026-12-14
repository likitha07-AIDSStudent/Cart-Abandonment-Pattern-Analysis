CREATE DATABASE cart_abandonment_analysis;
USE cart_abandonment_analysis;
SHOW TABLES;
SELECT COUNT(*) FROM cart_sessions;
SELECT COUNT(*) FROM checkout_event_log;
SELECT COUNT(*) AS Total_Sessions FROM cart_sessions;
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
#Analysis 2: checkout funnel analysis
     # count customers at each checkout stage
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
# Analysis 3: device wise cart abandonment
  # analyse abandonment by device type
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
# Analysis 4: product category wise abandonment
  # analyse product categories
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
# Analysis 5: time of day abandonment
  # analyse abandonment by time of day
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
# Analysis 6: identify the highest drop off stage
  # find the highest customer drop off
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