# Hands-on architecture exercises

## 1 — Compile and run (10–15 min)
Open compiled graph, click `fact_order_line`, identify parents. Inspect compiled SQL: `ref()` generates fully qualified names and dependency edges. Locate the source fixture and mart. Run all actions with batch 1. Query counts: 24 products, 30 product dimension versions, 1,200 orders, 2,400 lines, 384 PO lines, 3,360 daily inventory rows (35 dates × 96 SKU/warehouse pairs). All assertions should pass. These are expected outcomes, not cloud execution results.

## 2 — Model selection and historical prices
Query `dim_product` where product_id='P004'; two price versions. Join facts by product_key, not just product_id. Verify Nov 14 vs Nov 15 orders carry correct historical price. Explain why SCD2 is for business validity, while a Vault satellite records changes with a load timestamp. Compare the illustrative `hub_product` and `sat_product`. A true vault would ingest immutable history, distinguish business-effective from arrival timestamps and use links for relationships.

## 3 — Incremental load, late arrival and replay
1. Run `queries/02_incremental.sql` and record counts in batch 1. The late event is absent.
2. Set `lab_batch: "2"` in `workflow_settings.yaml`. Keep `inject_bad_data: "false"`. Execute all actions, **do not select full refresh**. Expect 1,300 orders, 2,600 order lines, 31 product history versions, 3,648 inventory rows (38 × 96). P024 is discontinued. Late event EV-LATE-001 appears with event date Nov 2 and arrival Dec 2; replay EV-BROWSE00001-view increases delivery_count by one.
3. Run all actions a second time without changes. Event counts and sums must stay stable. The fact uses `uniqueKey` to merge, `MAX(last_ingested_at)` as ingestion watermark and two-day overlap. The raw table retains previous deliveries, and changed IDs are re-aggregated over all their deliveries. No target partition restriction is applied: an old event may arrive late and restricting target partitions by recent event date could duplicate keys.
4. Backfill exercise: full refresh the event fact (or run all with full refresh) in batch 2 and compare counts. To return to batch 1, use full refresh so retained batch-2 rows disappear. This simulates replayable history, not a general deletion-aware CDC system. Production would persist source offsets/checkpoints and isolate backfills by bounded scope. More than two days of ingestion-time clock skew needs a separate backfill or guaranteed source offset.

## 4 — Incident and quality gate
Keep batch 2. Set `inject_bad_data: "true"`, run all actions. `stg_order_lines` intentionally contains one duplicate. `assert_order_line_integrity` should fail, preventing dependent `fact_order_line` from updating. Its built-in unique key check should also fail. Independent branches can still run; Dataform is not an atomic multi-table release. Inspect execution and assertion rows; alert the domain owner, correct source, set variable back to `false`, retry all. A stale previous fact may remain queryable. Production needs run IDs, last-successful publication, alert routing, recovery objectives and a separate readiness/publish gate for consumers.

## 5 — Cost and physical optimization
Run `queries/03_performance.sql`. In BigQuery query settings use dry run/estimated bytes, then review execution details. Compare identical SELECT columns and aggregation with and without partition date filter; use direct date predicates. Try product_id filter on clustered data. Small fixture data may show negligible savings; do not claim measured performance gain. Partition = skip dates; cluster = skip blocks within scanned partitions. Don't add infrastructure to fix poor SQL before measuring.

## 6 — Inventory and fulfillment
Run `queries/04_inventory.sql`. Trace SKU P004 from receipt to shipment to return and final ledger balance. Snapshot on_hand can be summed across products/warehouses for one date, not across dates. It is not ATP: no reservations or safety stock adjustments. Review supplier lead time and on-time delivery denominators.

## 7 — Governance, contracts and lineage
Identify raw email vs curated customer projection. Projection alone is not an access boundary: grant analyst access to marts/core only and configure authorized views or approved dataset grants as needed. Inspect explicit blocking assertion and lineage. Discuss how you would add policy tags/data policies, audit logs, catalog metadata, schema evolution approvals, and deletion handling. Check `docs/CONTRACTS.md`.

## 8 — Architecture discussion (not provisioned)
Sketch Pub/Sub + Dataflow for low-latency events; Cloud Storage + BigQuery for bulk/CDC landing; Dataform for in-warehouse transformations; Composer when coordinating external dependencies and cross-service SLAs. Discuss event-time vs arrival-time, at-least-once vs idempotent target, dead-letter routing, schema compatibility, IAM, release promotion, SLOs and cost. Use BigQuery scheduled Dataform release/workflow configs after validating manually; don't schedule the fixture unless needed. CI here is structural only; add actual compiler and SQL dry runs before production promotion.
