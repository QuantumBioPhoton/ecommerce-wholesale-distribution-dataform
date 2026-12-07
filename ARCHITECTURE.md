# Reference architecture & capability mapping

This is a proposed reference architecture for a generic Ecommerce Wholesale Distribution Business, not a description of an actual company implementation. It models seven commerce domains and associated architectural and operational controls.

| Architecture capability | Executable evidence | Production extension |
|---|---|---|
| ELT across commerce domains | raw SQL fixtures -> staging -> facts/marts | CDC/batch/API ingestion, contracts, replayable landing |
| Data modeling and BI | Kimball conformed dimensions, grain-specific facts, SCD2 | governed semantic metrics, cross-fact drill-across |
| Domain-driven design and MDM | PIM/OMS/WMS ownership examples, canonical product and customer IDs | stewardship, crosswalk, survivorship, golden record, versioned APIs |
| Data Vault / Inmon / lakehouse | Vault hub/satellite illustration; normalized source relationships | enterprise 3NF integration if appropriate; append-only vault with links; Cloud Storage/BigLake with open formats and lifecycle rules |
| Incremental/streaming | fact_web_event MERGE, late data and duplicate replay | Pub/Sub/Dataflow; dedup and delivery contracts; Dataform is batch SQL orchestration, not streaming transport |
| Operations | blocking assertion, simulated freshness SLO, full refresh/backfill exercises | independent source checkpoints, retries, alerts, incident runbooks, reconciliation and publish barriers |
| Performance | partitioned facts, clustering, test queries | dry runs, workload monitoring, scan budgets, reservation analysis, target partition filters only when safe |
| Governance | descriptions, explicit refs, sample PII projection, contracts | IAM, policy tags, catalog, privacy rights, retention and access audits |
| CI/CD & IaC | GitHub Actions structural validator | pinned compiler, SQL dry-run and integration in isolated project; Terraform for IAM/datasets/release configs |
| AI/ML | trailing shipped-demand metric and inventory cover | time-valid features, demand forecasting, availability bias, leakage tests and monitoring |

## Modeling vs delivery
- Kimball: dimensional analytics; order fact at line grain, inventory balance at SKU/warehouse/day. Inmon: enterprise normalized integration, not a streaming method. Data Vault: historical integration and audit; not a BI-ready star schema. DDD: domain ownership and vocabulary; can coexist with any warehouse model. Physical architecture (warehouse/lakehouse) and delivery (batch, CDC, streaming) are orthogonal.
- Product master is logically PIM-owned, suppliers procurement-owned, orders OMS-owned, physical stock WMS-owned, customer identity CRM-owned, sessions digital-commerce-owned. IDs are already mastered in the lab; no actual entity resolution implemented.
- Sales and finance use different clocks. A shipped-sales cohort is not the same as accounting-period recognized revenue. Payments reconcile cash captured/refunded, not revenue. Build separate financial event facts for period reporting.

## Proposed production flow
Cloud Storage immutable landing / Pub/Sub -> Dataflow or batch ingestion -> BigQuery staging -> governed core -> Dataform marts -> BI / ML. Composer only if external systems, multi-service dependency graph or cross-workflow recovery justify it. Cloud Run/Functions for lightweight API or event handlers; Secret Manager and IAM for credentials and execution identities. None of these extra services is required for this lab.
