SELECT * FROM `YOUR_PROJECT_ID.ewd_core.fact_inventory_movement` WHERE product_id='P004' AND warehouse_id='W01' ORDER BY movement_date,movement_id;
SELECT * FROM `YOUR_PROJECT_ID.ewd_core.fact_inventory_daily` WHERE product_id='P004' AND warehouse_id='W01' ORDER BY calendar_date;
SELECT * FROM `YOUR_PROJECT_ID.ewd_mart.mart_inventory_position` ORDER BY days_of_cover;
