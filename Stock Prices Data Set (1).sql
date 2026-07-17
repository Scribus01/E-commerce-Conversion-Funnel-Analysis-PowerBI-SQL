CREATE TABLE user_events (
     user_id VARCHAR(50),
	 session_id VARCHAR(50),
	 event_time TIMESTAMP,
	 event_type VARCHAR(50),
	 product_category VARCHAR(50),
	 device_type VARCHAR(20),
	 traffic_source VARCHAR(50)
)
SELECT
COUNT(*) AS total_events,
MIN(event_time) AS first_event,
MAX(event_time) AS last_event,
COUNT(DISTINCT user_id) AS total_users
FROM user_events;
SELECT DISTINCT event_type FROM user_events ORDER BY 1;
SELECT DISTINCT traffic_source, device_type FROM user_events;
SELECT
    traffic_source,
	COUNT(DISTINCT user_id) AS new_users,
	COUNT(DISTINCT session_id) AS sessions,
	ROUND(COUNT(*) * 1.0/ COUNT(DISTINCT session_id), 2) AS events_per_session
FROM user_events
GROUP BY 1 ORDER BY 2 DESC;
WITH user_flags AS (
   SELECT
    user_id,
    MAX(CASE WHEN event_type = 'product_view' THEN 1 ELSE 0 END) AS viewed,
    MAX(CASE WHEN event_type = 'add_to_cart' THEN 1 ELSE 0 END) AS added_cart,
    MAX(CASE WHEN event_type = 'visit' THEN 1 ELSE 0 END) AS visitor,
    MAX(CASE WHEN event_type = 'purchase' THEN 1 ELSE 0 END) AS purchased
   FROM user_events GROUP BY 1
) 
SELECT
  COUNT(DISTINCT CASE WHEN event_type = 'product_view' THEN user_id END) AS viewers,
  COUNT(DISTINCT CASE WHEN event_type = 'add_to_cart' THEN user_id END) AS cart,
  COUNT(DISTINCT CASE WHEN event_type = 'visit' THEN user_id END) AS visitors,
  COUNT(DISTINCT CASE WHEN event_type = 'purchase' THEN user_id END) AS buyers,
  ROUND(100.0 * COUNT(DISTINCT CASE WHEN event_type = 'view' THEN user_id END)
        / NULLIF(COUNT(DISTINCT CASE WHEN event_type = 'add_to_cart' THEN user_id END),0),2) AS view_to_cart_pct,
  ROUND(100.0 * COUNT(DISTINCT CASE WHEN event_type = 'purchase' THEN user_id END)
        / NULLIF(COUNT(DISTINCT CASE WHEN event_type = 'add_to_cart' THEN user_id END),0),2) AS cart_to_buy_pct
FROM user_events;
SELECT product_category,
  COUNT(*) FILTER (WHERE event_type='product_view') AS views,
  COUNT(*) FILTER (WHERE event_type='purchase') AS purchases,
  ROUND(100.0 * COUNT(*) FILTER(WHERE event_type='purchase')
        / NULLIF(COUNT(*) FILTER (WHERE event_type='product_view'),0),2) AS purchase_rate
FROM user_events WHERE product_category IS NOT NULL
GROUP BY 1 ORDER BY 3 DESC;
SELECT product_category, device_type, COUNT(*) FILTER (WHERE event_type='purchase') AS purchases
FROM user_events GROUP BY 1,2 ORDER BY 3 DESC;
SELECT
  traffic_source,
  COUNT(DISTINCT user_id) AS users,
  COUNT(DISTINCT CASE WHEN event_type = 'purchase' THEN user_id END) as buyers,
  ROUND(100.0 * COUNT(DISTINCT CASE WHEN event_type = 'purchase' THEN user_id END)
        / NULLIF(COUNT(DISTINCT user_id),0),2) AS conversion_rate
FROM user_events
GROUP BY 1
ORDER BY 3 DESC;
SELECT
   product_category,
   COUNT(*) FILTER (WHERE event_type = 'purchase') AS purchase
FROM user_events
WHERE product_category IS NOT NULL
GROUP BY 1
ORDER BY 2 DESC
LIMIT 5;
SELECT 
  DATE(event_time) AS day,
  COUNT(DISTINCT user_id) AS dau
FROM user_events
WHERE event_time >= CURRENT_DATE - INTERVAL '30 days'
GROUP BY 1
ORDER BY 1;
SELECT
  COUNT(DISTINCT user_id) AS cohort_size,
  ROUND(100.0 * COUNT(DISTINCT CASE WHEN DATE(event_time) = DATE(MIN(event_time) OVER (PARTITION BY user_id)) + 1 THEN user_id END) / COUNT(DISTINCT user_id), 2) AS d1_ret,
  ROUND(100.0 * COUNT(DISTINCT CASE WHEN DATE(event_time) = DATE(MIN(event_time) OVER(PARTITION BY user_id)) + 7 THEN user_id END) / COUNT(DISTINCT user_id), 2) AS d7_ret,
  ROUND(100.0 * COUNT(DISTINCT CASE WHEN DATE(event_time) = DATE(MIN(event_time) OVER(PARTITION BY user_id)) + 30 THEN user_id END) / COUNT(DISTINCT user_id), 2) AS d30_ret,
FROM user_events
SELECT
 device_type,
 traffic_source,
 COUNT(DISTINCT user_id) AS users,
 COUNT(DISTINCT CASE WHEN event_type = 'purchase' THEN user_id END) AS buyers
FROM user_events
GROUP BY 1,2
ORDER BY 3 DESC;
SELECT
  ROUND(100.0 * COUNT(DISTINCT CASE WHEN event_count = 1 THEN session_id END) / COUNT(DISTINCT session_id), 2) AS bounce_rate,
  ROUND(AVG(event_count), 2) AS avg_event_per_session,
  ROUND(AVG(session_minutes),2) AS avg_session_minutes
FROM (
 SELECT
   session_id,
   COUNT(*) AS event_count,
   EXTRACT(EPOCH FROM MAX(event_time) - MIN(event_time))/60 AS session_minutes
 FROM user_events
 GROUP BY 1
) AS sessio_stats;



  

   

