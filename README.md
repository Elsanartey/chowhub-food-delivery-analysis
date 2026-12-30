# ChowHub Food Delivery Analysis (2025)

**Author:** Elsa Nartey

**Tools:** PostgreSQL · pgAdmin · Python (pandas, Matplotlib, SQLAlchemy) · Jupyter

## Overview
ChowHub is a food delivery app connecting customers with restaurants and riders.
Management wanted a data-backed picture of 2025 before planning its 2026 expansion.
I restored the company database in PostgreSQL, answered 20 business questions with SQL,
then connected Python to the same database to clean and visualise the results.

## Project files
| File | Description |
|---|---|
| `chowhub_queries.sql` | All 20 SQL questions (joins, CTEs, window functions, CASE) |
| `chowhub_analysis.ipynb` | Python notebook: database connection, cleaning, charts, findings |
| `charts/` | Six charts used in the presentation |

## Key findings
![Slower deliveries get lower ratings](charts/02_delivery_time_vs_rating.png)

- **Strong growth:** food sales rose about 138% from January to December 2025 (295,714.80 total from 13,910 delivered orders).
- **Slow deliveries cost ratings:** average rating falls from 4.84 (under 30 min) to 3.26 (60+ min).
- **London is the busiest and slowest city:** 43% of delivered orders, 45.3 min average delivery.
- **Cash on Delivery is the riskiest payment method:** 19.4% cancelled, against 7.3% overall.
- **Peak demand:** Friday–Sunday, 6–9pm.
- **Fast Food sells most; Middle Eastern is rated highest (4.51).**

## Recommendations
1. Add riders (prioritising motorbikes) in London at weekend evening peaks.
2. Reduce Cash on Delivery cancellations with confirmation steps or prepayment incentives.
3. Grow Middle Eastern restaurant partnerships.
4. Re-engage the 247 customers who never ordered and the 246 who ordered once.

## Data quality notes
- Customer cities had 22 spellings for 5 cities (extra spaces, inconsistent capitals); cleaned with `INITCAP(TRIM(city))` / `.str.strip().str.title()`.
- Cities and payment methods differ from the original data dictionary; analysis uses the data as provided.
- 32.7% of delivered orders have no rating, so rating results reflect only customers who rated.
- The original backup contained a non-standard `pg_attver` column option that PostgreSQL 18 rejects; it was removed before restoring.

## How to run
1. Restore the `chowhub` database in PostgreSQL.
2. Run `chowhub_queries.sql` in pgAdmin's Query Tool.
3. Open `chowhub_analysis.ipynb` in Jupyter and run all cells. The database password is entered at run time and is not stored in the notebook.
