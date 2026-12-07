SELECT COUNT(*) row_count, COUNT(DISTINCT event_id) distinct_ids, SUM(delivery_count) total_deliveries, MAX(last_ingested_at) watermark
FROM `YOUR_PROJECT_ID.ewd_core.fact_web_event`;
SELECT * FROM `YOUR_PROJECT_ID.ewd_core.fact_web_event` WHERE event_id IN ('EV-LATE-001','EV-BROWSE00001-view');
SELECT * FROM `YOUR_PROJECT_ID.ewd_ops.ops_pipeline_health`;
