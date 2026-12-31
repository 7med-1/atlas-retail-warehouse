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

Requirements are Docker Compose v2, Bash and the six Atlas source files. The original course data includes customer records and is excluded from this repository. See the [input specification](docs/inputs.md) for column names and formats.

1. Place the six files in `data/` at the project root.
2. Copy `.env.example` to `.env` and set both passwords before the first start.
3. Run the following commands from the project root.

```bash
docker compose --profile etl config --quiet
bash run.sh
docker compose ps
```

The [runner](run.sh) starts PostgreSQL and Metabase, loads the snapshot, runs dbt models and tests, generates documentation and prints the reconciliation totals. Repeating it replaces the raw snapshot. Row IDs depend on file order and dimension IDs depend on sorted source codes. Rebuild the complete snapshot together.

| Service | Address |
|---|---|
| Metabase | http://localhost:3002 |
| PostgreSQL from the host | 127.0.0.1:5431 by default |
| PostgreSQL from Metabase | Host `postgres`, port `5432`, database `atlas`, schema `atlas_dbt` |

After the first build, serve the dbt lineage graph at http://localhost:8080 with the following command.

```bash
docker compose run --rm --service-ports etl python -m http.server 8080 --directory target
```

Use `docker compose stop` to pause the services. Named volumes retain database state and Metabase settings.

## Data checks

| Source | Input lines | Accepted | Rejected |
|---|---:|---:|---:|
| 2024 | 198,575 | 198,417 | 158 |
| 2025 | 220,378 | 220,194 | 184 |
| **Total** | **418,953** | **418,611** | **342** |

All 342 rejected lines reference product `P9999`, which is absent from the catalog. The [line reconciliation test](warehouse/tests/every_line_once.sql) checks each source ID individually. This catches a missing sale even when a duplicate makes the totals look correct.

The 29 dbt checks include [key and relationship tests](warehouse/models/schema.yml), [monetary identities](warehouse/tests/amounts.sql) and [expected counts](warehouse/tests/course_counts.sql). The count assertions target the original two-year snapshot.

## Recreate the dashboard

After Metabase setup, connect to the warehouse with a role that can read `atlas_dbt`. Save each [SQL file](metabase/queries) as a question and arrange the cards in three rows. The dashboard combines both years except for the monthly comparison. Percentage queries already return values on a 0–100 scale.

| Row | Questions | Visualization |
|---|---|---|
| 1 | 01–05 · Revenue, margin, margin rate, tickets, basket | Number cards |
| 2 | [Regions](metabase/queries/06_regions.sql) and [monthly sales](metabase/queries/07_evolution.sql) | Horizontal bars and two lines |
| 3 | [Segments](metabase/queries/08_segments.sql), [top products](metabase/queries/09_top_produits.sql) and [departments](metabase/queries/10_rayons.sql) | Donut, horizontal bars and columns |
