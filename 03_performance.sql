-- Run each query separately, inspect estimated bytes and actual job details.
SELECT product_id,SUM(net_shipped_sales) sales FROM `YOUR_PROJECT_ID.ewd_core.fact_order_line` GROUP BY product_id;
SELECT product_id,SUM(net_shipped_sales) sales FROM `YOUR_PROJECT_ID.ewd_core.fact_order_line` WHERE order_date BETWEEN DATE '2026-11-10' AND DATE '2026-11-12' GROUP BY product_id;
SELECT product_id,SUM(net_shipped_sales) sales FROM `YOUR_PROJECT_ID.ewd_core.fact_order_line` WHERE order_date BETWEEN DATE '2026-11-10' AND DATE '2026-11-12' AND product_id='P004' GROUP BY product_id;
-- US region job history; requires appropriate permissions.
SELECT job_id,creation_time,total_bytes_processed,total_bytes_billed,total_slot_ms,cache_hit
FROM `YOUR_PROJECT_ID.region-us.INFORMATION_SCHEMA.JOBS_BY_USER`
WHERE creation_time >= TIMESTAMP_SUB(CURRENT_TIMESTAMP(),INTERVAL 1 DAY) AND job_type='QUERY' ORDER BY creation_time DESC LIMIT 20;
