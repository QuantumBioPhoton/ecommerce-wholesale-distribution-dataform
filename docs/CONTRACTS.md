# Data contracts and metric semantics

All keys are synthetic strings. USD NUMERIC monetary values; integer unit counts. Dates UTC. `lab_batch` is a deterministic source snapshot selector, not a business event timestamp. Source tables are fixtures and may be rebuilt. Primary keys are asserted, not enforced as OLTP constraints.

| Core product | Grain / key | Owner (proposed) | Contract |
|---|---|---|---|
| dim_product | product_id + effective_date, surrogate product_key | Product | valid_to exclusive, one current version; fact point-in-time join |
| dim_customer | customer_id | Customer | no direct email; state and segment still subject to policy |
| dim_date | calendar_date | Platform | contiguous daily date spine |
| fact_order_line | order_line_id | Commerce | ordered, shipped, delivered and returned statuses; one shipment/return maximum in fixture |
| fact_procurement | po_line_id | Procurement | received qty <= ordered; one receipt maximum |
| fact_inventory_movement | movement_id | Warehouse | signed qty; opening + receipts - shipments + restockable returns |
| fact_inventory_daily | product_id + warehouse_id + calendar_date | Warehouse | cumulative signed movements, nonnegative; semi-additive |
| fact_web_event | event_id | Digital | duplicate deliveries same event payload; immutable ID; first/last arrival, delivery count |
| hub_product / sat_product | product_hk / product_hk + demo_load_ts | Platform | demo only; simulated timestamps; not append-only |

| Metric | Formula | Time grain / caveat |
|---|---|---|
| booked_sales | sum(quantity × historical unit price × (1-discount)), excluding cancellations | order date; before shipment, return, tax/freight |
| net_shipped_sales | shipped qty × net unit price minus observed refund | order-date cohort as of snapshot; not recognized revenue |
| net_cogs | shipped qty × historical cost minus cost of restockable returns | order-date cohort; damaged returns retain COGS |
| gross_margin_rate | (sum(net_shipped_sales)-sum(net_cogs))/sum(net_shipped_sales) | weighted ratio, do not average percentages |
| on_hand_qty | cumulative signed movement qty through date | one SKU/warehouse/date; not available-to-promise |
| avg_daily_units | shipped qty over last 14 calendar days / 14 | shipment date; demand proxy may underestimate demand during stockouts |
| days_of_cover | current on hand / avg_daily_units | snapshot; null when no observed demand |
| on_time_delivery_rate | delivered lines on/before promised date / delivered lines | excludes open deliveries; monitor backlog separately |
| on_time_rate | on-time received PO lines / received PO lines | excludes open POs; track open/overdue separately |
| avg_lead_days | average receipt_date - po_date | received PO lines only |
| conversion_rate | digital sessions with purchase event / all digital sessions | session date; purchase means order submitted, may later cancel; phone orders excluded |
| cash_net | sum(captures and negative refunds) | payment date; not revenue |

Do not sum distinct orders across categories or daily inventory across dates. Do not join multiple fact grains before pre-aggregating to a shared grain. For production, specify compatibility and ownership in versioned contracts, not only documentation. Additive nullable fields can be compatible; renames, type or grain changes require migration and consumers' approval.
