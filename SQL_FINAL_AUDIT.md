# HomeMatch — AI Final System Audit

The full criterion-by-criterion analysis, typed Crow's Foot ERD, mathematical normalization proofs, BR traceability matrix, legal/privacy scope, SQL/query reasoning, evolution log, and role reflection drafts are maintained in [LAB3_FINAL_DOSSIER.md](LAB3_FINAL_DOSSIER.md). The extracted source criteria are recorded in [Lab3_Specification.md](Lab3_Specification.md).

## System reviewed

PostgreSQL 16 schema from Alembic revisions 0001–0003 and standalone `sql/01_schema_ddl.sql`; idempotent seed `sql/02_data_seed.sql`; five analytics queries in `sql/03_business_queries.sql`; concurrency demo in `sql/04_concurrency_demo.sql`; FastAPI routers/models; static client and view-backed analytics dashboard.

The course PDF names MySQL/InnoDB. This repository follows the previously approved PostgreSQL variant: SQLSTATE 23505/23503 and PostgreSQL `FOR UPDATE` provide corresponding database behavior. The scripts are PostgreSQL-specific, not MySQL Workbench scripts.

## Pros

- Foreign keys, unique keys, check constraints, cascades, and a deferred cross-table trigger protect data invariants at the database layer.
- Preferences, favorites, conversations, messages, and images are normalized into relational child/association tables.
- SQLAlchemy writes are transactional; API commits roll back and translate PostgreSQL unique/FK conflicts to understandable HTTP 409 responses.
- Favorite writes lock the parent listing row until commit, while a unique association key remains a second duplicate guard.
- Dynamic reporting views feed the live dashboard; aggregates are calculated when queried rather than stored as stale totals.
- Public listing DTOs omit account email and profile introduction; profile details require authentication.
- The 52-listing seed spans complementary listing types, four cities, varied amounts, dates, and preferences. It is deterministic and rerunnable.

## Cons and limits

- The subtype trigger is harder to reason about and migrate than a single-table constraint; tests and transaction-aware migration review are needed when post types change.
- Free-text locations create spelling variants and exact-match misses.
- Type-dependent monthly amount columns permit irrelevant NULLs and force the application to interpret the active amount.
- Message participant membership is enforced by the API, not a database constraint; direct SQL access could bypass that authorization rule.
- The analytics are descriptive summaries over synthetic seed data, not evidence of user demand, matching accuracy, or financial ROI.
- The current app has no invoice, payment-card, TCKN, or legal-document entity. Gapless numbering is therefore out of scope; PostgreSQL sequences cannot promise gaplessness through rollback.
- This audit does not certify KVKK/GDPR compliance or show a production load, backup/restore, privacy-impact, or live-browser walkthrough.

## Audit judgment

The project now has a coherent PostgreSQL Lab 3 implementation for schema integrity, query analysis, transaction locking, live CRUD, and dynamic database-view analytics. Remaining evidence-dependent items are instructor-recorded PostgreSQL approval, verified live deployment walkthrough, original Lab 1/2 feedback absent from the repository, and four actual members personalizing/owning the reflection drafts. See the dossier for specific criteria and rehearsal steps.
