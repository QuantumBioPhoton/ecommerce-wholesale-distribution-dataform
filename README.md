# Ecommerce Wholesale Distribution Business | BigQuery + Dataform

Independent, AI-assisted practice project modeling a generic Ecommerce Wholesale Distribution Business. Product families and selected manufacturer model references are informed by publicly available retail catalog information; all lab SKUs, prices, suppliers, warehouse regions, transactions and volumes are synthetic. No real customer records, internal schemas or company operational data are included. This is a reference implementation, not a representation of an actual company.

## 1. Run it first (no CSV upload)

1. Create a **private GitHub repository** named `ecommerce-wholesale-distribution-dataform` (empty, no README). Extract the ZIP, open PowerShell in the folder containing `workflow_settings.yaml`. If using a different project, set it here by adding `defaultProject: YOUR_ACTUAL_PROJECT_ID` to that file. Without it, managed Dataform uses the repository's project. Keep BigQuery location `US` throughout.
2. Commit and push the extracted files (not the parent folder). Replace YOUR_GITHUB_USERNAME in the command:

```powershell
git init
git add --all
git status --short
git commit -m "Initial synthetic commerce Dataform lab"
git branch -M main
git remote add origin https://github.com/YOUR_GITHUB_USERNAME/ecommerce-wholesale-distribution-dataform.git
git push -u origin main
git ls-tree -r --name-only HEAD
```

Run these commands from the extracted repository root (the directory containing `workflow_settings.yaml`). Git stages nested directories and hidden files recursively; the final command lists all tracked paths, including `.github/workflows/validate.yml` and `.gitignore`. Do not upload the ZIP itself to GitHub. The repository root on GitHub must contain `definitions/`, `includes/`, and `workflow_settings.yaml` directly, not inside another parent directory.

3. Create or select a dedicated billing-enabled Google Cloud sandbox project; enable BigQuery, Dataform and Secret Manager APIs. Set a budget alert (not a hard cap). See [Google quickstart](https://docs.cloud.google.com/dataform/docs/quickstart-connect-git-repo).
4. In BigQuery Dataform, create repository `ecommerce-wholesale-distribution-dataform`. Pick a supported repository region (e.g. us-central1); BigQuery datasets use the `US` multi-region specified in settings. Choose your Google Account credentials for interactive execution if available, or a dedicated custom service account. Execution identity needs BigQuery Job User on the project and Data Editor on the lab datasets (or project-level Data Editor **only in a dedicated sandbox**, to permit creation). If restricting to datasets, precreate `ewd_raw`, `ewd_staging`, `ewd_core`, `ewd_vault`, `ewd_mart`, `ewd_ops`, `ewd_assertions` in US. For custom service account impersonation, follow the [IAM setup](https://docs.cloud.google.com/dataform/docs/create-repository) and [strict act-as requirements](https://docs.cloud.google.com/dataform/docs/strict-act-as-mode); do not execute as the default Dataform service agent. Your user also needs appropriate Dataform permissions.
5. In repository settings, connect the Git remote to the GitHub HTTPS URL, default branch `main`. Follow console instructions to supply a narrowly scoped GitHub token via Secret Manager (never commit a token). Grant the Dataform service agent access only to the token secret as required. Create a development workspace and pull `main` if not already populated. Open `workflow_settings.yaml`, verify it targets the sandbox project and `lab_batch: "1"`.
6. Open **Compiled graph**. Check that there are no compilation errors. Select **Start execution > Execute actions > All actions**, with the custom identity or user credentials. Inspect workflow execution logs and assertion outcomes. This creates all data in BigQuery from SQL, no additional ingestion steps.
7. In BigQuery Explorer, open `ewd_mart.mart_product_lifecycle` first, then `ewd_core.fact_order_line`. Run `queries/01_explore.sql` after replacing `YOUR_PROJECT_ID` everywhere. Other queries and the exercises are in `docs/LABS.md`.

## 2. What is implemented

```mermaid
flowchart LR
 P[PIM / catalog history] --> D[Product SCD2 dimension]
 P --> V[Vault hub + satellite example]
 PO[Procurement / receipts] --> FP[Procurement fact]
 OMS[Orders / customers] --> ST[Canonical staging + quality gate]
 ST --> F[Order-line lifecycle fact]
 D --> F
 W[Shipments / returns] --> F
 PO --> L[Inventory movement ledger]
 W --> L
 L --> I[Daily inventory snapshot]
 E[Web event deliveries] --> M[Incremental event MERGE]
 F --> BI[Sales / fulfillment / lifecycle marts]
 FP --> BI
 I --> BI
 M --> B[Marketing funnel]
```

| Dataset | Purpose |
|---|---|
| ewd_raw | Deterministic source fixtures: OMS, PIM, WMS, procurement, payments, sessions and event deliveries |
| ewd_staging | Canonical line interface, explicit customer projection |
| ewd_core | Conformed dimensions; lifecycle, procurement, ledger, snapshot and incremental event facts |
| ewd_vault | Optional illustrative hub and satellite (not a production Raw Vault) |
| ewd_mart | Six business-facing data products |
| ewd_ops | Source health metrics |
| ewd_assertions | Dataform-generated assertion views; passing assertion returns zero rows |

The source has 24 products, 6 suppliers, 4 warehouse regions, 300 customers, 1,200 initial orders / 2,400 lines; batch 2 adds 100 orders / 200 lines. Two batch snapshots advance from 2026-11-30 to 2026-12-03. The generated order dates are in November 2026. All timestamps UTC. `sample_data/product_catalog.csv` mirrors the inline seed; it is a reference, not an input required for the first run.

**Important:** The raw tables are rebuilt fixture snapshots; this is not actual ingestion, CDC, or streaming. The event table is the only incremental Dataform model. A full rebuild of mutable order facts is deliberate for correctness in a small lab. This repository is not a production system and does not provision IAM, networking, or GCP infrastructure. The fixture intentionally simplifies partial shipments, taxes, freight, reservations, split receipts, finance and inventory availability.

## 3. Study path

Read `docs/LABS.md` for hands-on tasks in recommended order; `docs/ARCHITECTURE.md` for architecture capabilities and production design decisions; `docs/CONTRACTS.md` for grain/metric semantics. `docs/LINEAGE.csv` records SQLX dependencies. `scripts/validate_repo.py` is a standard-library structural test, also run in GitHub Actions. It does not replace actual Dataform compilation or BigQuery execution.

## 4. Cleanup

When finished, remove any schedules first. Delete only the seven lab datasets in the sandbox and the lab repository / Git token secret if no longer needed. Revoke the test Git token. Do not delete any shared project resources. Storage and query charges may apply.

## Sources

- Google Dataform: https://docs.cloud.google.com/dataform/docs/create-tables ; https://docs.cloud.google.com/dataform/docs/test-data ; https://docs.cloud.google.com/dataform/docs/dependencies ; https://docs.cloud.google.com/dataform/docs/manage-repository
