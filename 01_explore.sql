-- Replace YOUR_PROJECT_ID with your sandbox project ID in every query.
SELECT * FROM `YOUR_PROJECT_ID.ewd_mart.mart_product_lifecycle` ORDER BY net_sales DESC;
SELECT * FROM `YOUR_PROJECT_ID.ewd_core.fact_order_line` WHERE order_id='O00001';
SELECT * FROM `YOUR_PROJECT_ID.ewd_core.dim_product` WHERE product_id='P004' ORDER BY effective_date;
SELECT * FROM `YOUR_PROJECT_ID.ewd_mart.mart_supplier_scorecard`;
SELECT * FROM `YOUR_PROJECT_ID.ewd_mart.mart_fulfillment`;
SELECT * FROM `YOUR_PROJECT_ID.ewd_mart.mart_marketing_funnel` ORDER BY session_date DESC LIMIT 20;
