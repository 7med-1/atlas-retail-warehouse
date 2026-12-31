# Atlas retail warehouse

A PostgreSQL warehouse for two years of checkout data from 13 stores in Morocco. The checkout system changed in 2025, so the two exports encode dates, prices and field separators differently. This project reconciles both formats at the receipt-line level.

[Pipeline](#pipeline) · [Run locally](#run-locally) · [Data checks](#data-checks) · [Dashboard SQL](metabase/queries)

![Atlas sales dashboard showing revenue by region and month, customer segments, product margins and department margin rates](docs/dashboard.png)

Revenue grew **12.62%** in 2025. Ticket volume rose 11.3% while average basket value rose 1.2%. Most of the growth came from more transactions.

| Metric | 2024 | 2025 |
|---|---:|---:|
| Revenue (MAD) | 5,225,274.44 | 5,884,480.02 |
| Tickets | 65,276 | 72,659 |
| Average basket (MAD) | 80.05 | 80.99 |
| Estimated margin rate | 21.71% | 23.09% |

## Pipeline

```mermaid
flowchart LR
    CSV[Six CSV files] -->|Python COPY| R[(atlas_raw)]
    R --> S[stg_ventes]
    R --> D[Store, product and customer dimensions]
    C[Calendar] --> I[int_ventes]
    D --> I
    S --> I
    I --> F[fait_ventes]
    I --> X[rejets_ventes]
    F --> M[Metabase]
    D --> M
    C --> M
```

The [loader](etl/main.py) refreshes all six raw tables in one transaction. It preserves the original text and records each row's position in its file. The [sales staging model](warehouse/models/staging/stg_ventes.sql) parses each year's dates and uses `UNION ALL` to retain repeated items on the same receipt.

The [intermediate model](warehouse/models/intermediate/int_ventes.sql) uses left joins so an unknown product remains visible in the rejection report. A missing loyalty card maps to the anonymous customer `C00000`. Those purchases still count toward revenue.

The [fact table](warehouse/models/marts/fait_ventes.sql) stores one accepted receipt line. Count distinct tickets for basket size and divide total margin by total revenue for the margin rate. Purchase costs come from the product catalog, so historical margins are estimates.

## Run locally

To reproduce the dashboard above, you need **the six original Atlas course files**. They contain customer records and are excluded from GitHub. The [input specification](docs/inputs.md) lists the required headers, separators and date formats. A different dataset will produce different figures and may fail the snapshot tests.

### 1. Clone the project

Use Git, Bash and Docker Compose v2. On Windows, run the commands in WSL with Docker Desktop running. Python and dbt run inside Docker. The first build needs internet access.

```bash
git clone https://github.com/7med-1/atlas-retail-warehouse.git
cd atlas-retail-warehouse
docker compose version
mkdir -p data
```

Copy the original files into the new directory. Keep the following names and capitalization.

```text
data/
├── clients.csv
├── familles.csv
├── magasins.csv
├── produits.csv
├── ventes_2024.csv
└── ventes_2025.csv
```

### 2. Create the local environment file

From the repository root, copy the [template](.env.example) once. This command preserves an existing configuration.

```bash
cp -n .env.example .env
```

Open `.env` in your editor. Fill in both blank passwords with different values before starting Docker. To generate them, run `openssl rand -hex 24` twice and paste one result into each blank field. Git ignores the local file.

```dotenv
POSTGRES_PASSWORD=
METABASE_DB_PASSWORD=
POSTGRES_PORT=5431
COMPOSE_PROJECT_NAME=atlas_retail
```

| Variable | Purpose |
|---|---|
| `POSTGRES_PASSWORD` | Password for `atlas_user` in the warehouse. Use this when connecting Metabase to Atlas. |
| `METABASE_DB_PASSWORD` | Password for the internal database where Metabase stores accounts and dashboards. |
| `POSTGRES_PORT` | Host port. Change it if another service uses 5431. |
| `COMPOSE_PROJECT_NAME` | Selects the project's containers and volumes. Keep your existing value when resuming a previous installation. |

PostgreSQL sets the role passwords when it initializes an empty volume. Editing the file later does not update existing database roles. Keep the original credentials when reusing a volume.

### 3. Build and verify

```bash
docker compose --profile etl config --quiet
bash run.sh
docker compose ps
```

The [runner](run.sh) starts PostgreSQL and Metabase, loads the six files, runs dbt and generates documentation. A successful build shows **10 models and 29 tests** with zero errors. The final table should show 13 stores, 162 products, 2,601 customer records, 731 dates, 418,611 accepted lines and 342 rejects.

The ETL container exits after each build. PostgreSQL and Metabase stay running. Continue to [Recreate the dashboard](#recreate-the-dashboard) once Metabase finishes starting.

### 4. Resume or refresh

| Command | Effect |
|---|---|
| `docker compose stop` | Stop services and retain their volumes. |
| `docker compose up -d postgres metabase` | Resume the saved warehouse and dashboard without loading files. |
| `bash run.sh` | Replace the raw snapshot and rebuild all models and tests. |

Source row IDs depend on file order and dimension IDs depend on sorted source codes. Refresh the entire snapshot together.

To explore the dbt lineage graph, run the following command and open http://localhost:8080. Press Ctrl+C when finished.

```bash
docker compose run --rm --service-ports etl python -m http.server 8080 --directory target
```

## Data checks

| Source | Input lines | Accepted | Rejected |
|---|---:|---:|---:|
| 2024 | 198,575 | 198,417 | 158 |
| 2025 | 220,378 | 220,194 | 184 |
| **Total** | **418,953** | **418,611** | **342** |

All 342 rejected lines reference product `P9999`, which is absent from the catalog. The [line reconciliation test](warehouse/tests/every_line_once.sql) checks each source ID individually. This catches a missing sale even when a duplicate makes the totals look correct.

The 29 dbt checks include [key and relationship tests](warehouse/models/schema.yml), [monetary identities](warehouse/tests/amounts.sql) and [expected counts](warehouse/tests/course_counts.sql). The count assertions target the original two-year snapshot.

## Recreate the dashboard

1. Open [Metabase](http://localhost:3002) and create your administrator account. Choose a separate web login password. If the page is still starting, check `docker compose logs --tail=30 metabase`.
2. Add a PostgreSQL connection during setup or through **Admin settings → Databases → Add a database**.

| Field | Value |
|---|---|
| Display name | Atlas Data Warehouse |
| Host | `postgres` |
| Port | `5432` |
| Database | `atlas` |
| Username | `atlas_user` |
| Password | The value of `POSTGRES_PASSWORD` in your local `.env` |
| Schema to browse | `atlas_dbt` |

Metabase connects through the Docker network. A desktop SQL client uses `127.0.0.1` and the host port from `.env`.

3. Open **New → SQL query**, select **Atlas Data Warehouse** and run `SELECT * FROM atlas_dbt.controle;`. Compare the result with the totals printed by the runner.
4. Create a dashboard named **Atlas — Tableau de bord des ventes**. The build creates the warehouse tables. The dashboard is assembled manually on a fresh installation.
5. Run each of the [ten SQL files](metabase/queries) separately, choose the visualization below, save the question and add it to the dashboard. The first card should show **11,109,754.46 MAD**.

The dashboard combines both years except for the monthly comparison. Use a percent suffix for rates because the queries already return values on a 0–100 scale.

| Row | Questions | Visualization |
|---|---|---|
| 1 | 01–05 · Revenue, margin, margin rate, tickets, basket | Number cards |
| 2 | [Regions](metabase/queries/06_regions.sql) and [monthly sales](metabase/queries/07_evolution.sql) | Horizontal bars and two lines |
| 3 | [Segments](metabase/queries/08_segments.sql), [top products](metabase/queries/09_top_produits.sql) and [departments](metabase/queries/10_rayons.sql) | Donut, horizontal bars and columns |
