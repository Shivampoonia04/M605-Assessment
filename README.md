# ReelDock (M605)

Media Campus kit desk database project: **MySQL (SQL)** for loans and inventory, **MongoDB (NoSQL)** for flexible gear feedback notes.

Author: Shivam · GH1061529

## Motivation and scope

On a media campus, cameras and audio kits are often tracked in chat or spreadsheets. That causes double booking and lost gear. ReelDock keeps structured loan records in MySQL and stores free-form post-loan condition notes in MongoDB.

**In scope:** relational schema, keys/constraints, triggers, transactions, indexes, analytical SQL, MongoDB collections/aggregations, simple Python cross-check, Spring Boot desk UI.

**Out of scope:** payments, full LMS integration, mobile apps.

## Architecture

| Store | Port | Role |
|-------|------|------|
| MySQL 8 | 3308 | members, kits, loans, productions, reviews, loan_audit |
| MongoDB 7 | 27018 | gear_notes, desk_events |
| Spring Boot UI/API | 8089 | desk application |

ERD image (export from Workbench after reverse-engineering): `photos/fig0-er.png`

## Why SQL + NoSQL together

- **SQL** fits loans and foreign keys (one kit cannot be OUT twice without rules).
- **NoSQL** fits messy desk notes (tags, condition text) that change shape often.

## Install and run

1. Start Docker Desktop.
2. From this folder:

```powershell
docker compose up -d
```

3. (Optional) Apply standalone SQL extras after tables exist:

```powershell
docker exec -i reeldock-mysql mysql -ureel_user -preel_bay_47 reeldock < db/sql/triggers.sql
```

4. Run the Java app (VS Code → open `ReelDockApplication.java` → Run). First start seeds **100+** rows per main table.
5. Open http://localhost:8089/
6. Load Mongo sample data:

```powershell
docker exec -i reeldock-mongo mongosh --quiet < db/mongo/collections.js
docker exec -i reeldock-mongo mongosh --quiet < db/mongo/indexes.js
docker exec -i reeldock-mongo mongosh --quiet < db/mongo/sample_data.js
```

## SQL scripts (inspect these first)

| File | Purpose |
|------|---------|
| `db/sql/schema.sql` | Tables, PKs, FKs, uniques, checks, indexes |
| `db/sql/triggers.sql` | Loan insert/update → kit status + audit |
| `db/sql/transactions.sql` | COMMIT and ROLLBACK demos |
| `db/sql/analytics.sql` | Business questions + counts |
| `db/sql/validation.sql` | Integrity checks / invalid examples |
| `db/sql/queries.sql` | Day-to-day desk queries + EXPLAIN |

## MongoDB scripts

| File | Purpose |
|------|---------|
| `db/mongo/collections.js` | Collections + JSON schema validation |
| `db/mongo/indexes.js` | Indexes |
| `db/mongo/sample_data.js` | 120 documents each |
| `db/mongo/queries.js` | Find examples |
| `db/mongo/aggregations.js` | Avg stars / condition / events |

## Python integration

```powershell
pip install mysql-connector-python pymongo
python db/python/database_connections.py
python db/python/integration.py
```

## Keys (short map)

- **Primary:** `members.id`, `kits.id`, `loans.id`, …
- **Unique / candidate:** `members.campus_id`, `kits.tag`, `kits.serial`, `productions.slug`
- **Alternate:** `members.mail` (also unique)
- **Foreign:** `loans.member_id` → members, `loans.kit_id` → kits, etc.
- **Composite index (not PK):** `(kit_id, status)` on loans for open-loan lookups

## Triggers and transactions

- Triggers keep kit status aligned with OPEN/RETURNED loans and write `loan_audit`.
- `transactions.sql` shows a committed checkout and a rolled-back insert.

## Photos

![ER](photos/fig0-er.png)
![Counts](photos/fig1-counts.png)
![Desk](photos/fig2-desk.png)
![Conflict](photos/fig3-conflict.png)

## Testing checklist

1. `analytics.sql` record counts ≥ 100  
2. Invalid FK / CHECK inserts fail (`validation.sql`)  
3. Trigger updates kit + audit  
4. ROLLBACK leaves no loan note  
5. Mongo counts ≥ 100  
6. Python script prints both stores  

## Credentials

- MySQL: `reel_user` / `reel_bay_47` @ localhost:3308 / `reeldock`  
- MongoDB: localhost:27018 / `reeldock_mongo`
