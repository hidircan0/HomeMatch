# HomeMatch — Lab 3 Final Technical Dossier

## DBMS choice and specification alignment

The supplied course specification names MySQL/InnoDB and MySQL error numbers. This repository and the previously approved instructor variant use PostgreSQL 16. The project therefore implements equivalent PostgreSQL behavior: SQLSTATE `23505` corresponds to duplicate/unique violations; `23503` covers foreign-key violations that MySQL reports as 1451/1452; PostgreSQL supports transactional row locking with `SELECT ... FOR UPDATE`. The scripts, migrations, and setup are PostgreSQL-specific and are not claimed to execute in MySQL Workbench. Confirm that the instructor's prior approval is recorded with the submission.

## Rubric traceability and current evidence

| Rubric item | Implementation/evidence | Status / limitation |
|---|---|---|
| Competitive differentiation and schema evolution (10) | This report's Problem/Solution and Changelog sections | Differentiation is a product hypothesis; no customer study or measured ROI dataset was supplied. Lab 1 source artifacts are absent, so only repository-verifiable migration history is claimed. |
| ERD and normalization (15) | Typed Crow's Foot ERD and proofs below | Covers the current migrated schema. Verify it against the deployed database after applying revision 0003. |
| DDL and seed (15) | `sql/01_schema_ddl.sql`, `sql/02_data_seed.sql` | PostgreSQL equivalent, UTF-8, FKs/cascades, deferred subtype checks, idempotent sample data: 12 users, 52 listings, 52 subtype rows (116 rows total across core entities). |
| Advanced queries and concurrency (10) | `sql/03_business_queries.sql`, `sql/04_concurrency_demo.sql`, `routers/me.py` | Five analytical queries plus a sixth view read. Favorite creation locks the parent listing with `FOR UPDATE` until the transaction commits. |
| AI audit/reflections (10) | `SQL_FINAL_AUDIT.md` and reflection drafts below | Drafts require each actual member to personalize and own their reflection; no names or personal experiences were provided. |
| Interactive CRUD (15) | FastAPI + PostgreSQL + HTML/JS; owned listing create/read/update/delete and archive; `/analytics/dashboard` | PostgreSQL error handling is wired for 23505/23503. A live browser/database run still requires starting Compose and completing a real-user walkthrough. |
| Traceability/privacy/numbering (10) | Business-rule matrix and privacy assessment below | TCKN, cards, invoices, and sequential legal documents do not exist in the current product. They are explicitly out of scope; no fake numbering or unnecessary sensitive fields were introduced. |
| Individual defense (15) | ERD, proofs, query notes, and four reflection drafts | The system cannot establish whether individual members can answer orally; the team must rehearse all sections. |

The role weights and points above are reproduced from the specification. They are not a prediction of the instructor's grade.

## Product differentiation and problem/solution fit

HomeMatch focuses on the roommate decision rather than generic property inventory. Its two explicit listing types model complementary needs (a person seeking a room and a household offering one). Type-specific preferences are stored in one-to-one subtype tables, so the match operation can compare budget, location, move-in date, sleep schedule, cleanliness, guests, pets, and smoking compatibility. A listing's monthly budget/share is entered by a user and displayed as supplied; the product does not imply rent calculation, payment collection, tenant screening, or legal matching guarantees.

| Workflow problem in an unstructured listing/chat workflow | HomeMatch mechanism | Expected operational benefit (not yet measured) |
|---|---|---|
| People compare incompatible offers manually | Complementary post types and budget/location filters | Less time spent reviewing offers that cannot meet the seeker's constraints |
| Lifestyle expectations are buried in free text | Typed preference/rule rows and a scored match breakdown | More consistent pre-contact comparison and fewer avoidable mismatches |
| Saves and conversations are disconnected from a listing | Favorite and conversation foreign keys point to the post | Context remains attached to the listing and cascades cleanly when removed |
| Duplicate accounts/listing interactions or orphan rows | Unique constraints, FKs, and PostgreSQL SQLSTATE handling | Database rejects invalid concurrent writes rather than silently accepting them |
| Personal details are exposed on public listings | Public detail excludes profile introduction; profile requires authentication | Data minimization at the public API boundary |

A defensible ROI calculation requires observed baseline and post-launch measures. Use `time_saved = (baseline_minutes_per_candidate - platform_minutes_per_candidate) × candidates_reviewed` and `avoided_cost = avoided_failed_moves × measured_average_cost_per_failed_move`; neither input is currently measured, so no monetary ROI is claimed. Comparison is against spreadsheet/classified-listing workflows as a category, not a claim about named competitors.

## Repository-verifiable schema evolution log

| Revision/evidence | Earlier state | Correction and effect |
|---|---|---|
| `0001_initial.py` | Preferences were JSON columns embedded in `roommate_posts`; surrogate IDs used generic `id` names. | Establishes the original MVP schema. It already included user/post, favorites, conversations, messages, images, FKs, and several unique keys. |
| `0002_normalize_post_preferences_and_keys.py` | Embedded preferences and generic key names remained; subtype validity was application-only. | Renamed PK/FK columns to entity-specific names; moved preferences to `seeker_lifestyles` and `household_rules`; added enum checks and deferred cross-table constraint triggers requiring the correct subtype. |
| Lab 3 `0003_reporting_views.py` | No reusable dynamic database reporting views. | Added live `vw_listing_analytics` and `vw_platform_kpis`; dashboard reads these views. |
| Lab 3 API/UI updates | No common SQLSTATE mapping, missing owned-post edit/permanent-delete controls and analytic dashboard. | Mapped PostgreSQL 23505/23503 to HTTP 409; completed owned-listing CRUD/archive; wired a view-backed dashboard. Favorite insertion now locks the parent listing row during its write transaction. |
| Lab 3 deployment audit | Nginx proxied to API port 8000 while Uvicorn listens on 8009; Docker image omitted `database_errors.py`. | Aligned the Nginx API/upload proxy and exposed port with Uvicorn; included the error translator in the API image. |

The old Lab 2 diagrams/reports were intentionally removed per project direction. The repository does not contain enough evidence to reconstruct every Lab 1/2 critique. The team should append its original instructor feedback and any missing historical corrections rather than inventing them.

## Typed physical Crow's Foot ERD

```mermaid
erDiagram
  USERS {
    uuid user_id PK
    varchar_320 email UK
    varchar_255 password_hash
    varchar_80 display_name
    text intro
    timestamptz created_at
  }
  ROOMMATE_POSTS {
    uuid post_id PK
    uuid author_user_id FK
    varchar_32 post_type
    varchar_120 title
    text description
    varchar_80 city
    varchar_80 district
    date available_from
    numeric_10_2 monthly_budget
    numeric_10_2 monthly_share
    varchar_20 room_type
    integer total_roommates
    varchar_300 utilities_note
    boolean is_active
    timestamptz created_at
    timestamptz updated_at
  }
  SEEKER_LIFESTYLES {
    uuid post_id PK,FK
    boolean smokes
    boolean has_pets
    varchar_16 sleep_schedule
    varchar_16 cleanliness
    varchar_16 guest_frequency
  }
  HOUSEHOLD_RULES {
    uuid post_id PK,FK
    boolean smoking_allowed
    boolean pets_allowed
    varchar_16 sleep_schedule
    varchar_16 cleanliness
    varchar_16 guest_frequency
  }
  POST_IMAGES {
    uuid image_id PK
    uuid post_id FK
    varchar_500 object_key UK
    varchar_80 content_type
    timestamptz created_at
  }
  FAVORITES {
    uuid favorite_id PK
    uuid user_id FK
    uuid post_id FK
    timestamptz created_at
  }
  CONVERSATIONS {
    uuid conversation_id PK
    uuid post_id FK
    uuid starter_user_id FK
    timestamptz created_at
  }
  MESSAGES {
    uuid message_id PK
    uuid conversation_id FK
    uuid sender_user_id FK
    text body
    timestamptz created_at
  }
  USERS ||--o{ ROOMMATE_POSTS : authors
  ROOMMATE_POSTS ||--o| SEEKER_LIFESTYLES : seeker_subtype
  ROOMMATE_POSTS ||--o| HOUSEHOLD_RULES : offer_subtype
  ROOMMATE_POSTS ||--o{ POST_IMAGES : has
  USERS ||--o{ FAVORITES : saves
  ROOMMATE_POSTS ||--o{ FAVORITES : receives
  ROOMMATE_POSTS ||--o{ CONVERSATIONS : discusses
  USERS ||--o{ CONVERSATIONS : starts
  CONVERSATIONS ||--o{ MESSAGES : contains
  USERS ||--o{ MESSAGES : sends
```

Both subtype relationships are drawn as optional one-to-one individually; the deferred trigger enforces exactly one of them for each committed post. Favorites and conversations are explicit junction/association relations for their many-to-many business relationships. FK delete actions cascade through post/user-owned dependent data.

## Mathematical normalization proofs

Notation: `X → Y` means X functionally determines Y. Candidate keys and dependencies are evaluated against the declared schema/business rules, not inferred from sample values.

### 1. `users`

Relation `U(user_id, email, password_hash, display_name, intro, created_at)`.

- Candidate keys: `{user_id}` and `{email}` (email has a UNIQUE constraint).
- Business FDs: `user_id → email, password_hash, display_name, intro, created_at`; `email → user_id, password_hash, display_name, intro, created_at` under the unique-email rule.
- **1NF:** Each column has one scalar value; there are no repeating profile columns or arrays.
- **2NF:** Both candidate keys are single attributes, so no non-key attribute can depend on a proper subset of a key.
- **3NF:** Every nontrivial FD has a candidate key as determinant. No profile attribute is duplicated in this relation as a transitive lookup such as a city name. Therefore it is also BCNF under these stated FDs.

### 2. `roommate_posts`

Relation `P(post_id, author_user_id, post_type, title, description, city, district, available_from, monthly_budget, monthly_share, room_type, total_roommates, utilities_note, is_active, created_at, updated_at)`.

- Candidate key: `{post_id}`. `author_user_id` references a user but does not determine a post: one member may author many posts.
- FD: `post_id → author_user_id, post_type, title, description, city, district, available_from, monthly_budget, monthly_share, room_type, total_roommates, utilities_note, is_active, created_at, updated_at`.
- **1NF:** Every field is atomic; multiple images and lifestyle attributes are not stored as repeating groups in this row.
- **2NF:** The only candidate key is a single column, so partial dependency is impossible.
- **3NF/BCNF:** Under the declared rules, every nontrivial determinant is the key `post_id`. Author name/email are intentionally not copied here; they are obtained through `author_user_id → users`. Type-specific details live in subtype tables. The relation meets BCNF for these dependencies.
- Monthly values have conditional meaning by `post_type`; this is a semantic-nullability limitation, not a transitive FD. Separate seeker/offer base relations could remove it if the product's type model grows.

### 3. `favorites`

Relation `F(favorite_id, user_id, post_id, created_at)` with `UNIQUE(user_id, post_id)`.

- Candidate keys: `{favorite_id}` and `{user_id, post_id}`.
- FD: `(user_id, post_id) → favorite_id, created_at`; also `favorite_id → user_id, post_id, created_at`.
- **1NF:** One user/post association per row; no embedded lists.
- **2NF:** `created_at` is determined by the whole composite alternate key, not by `user_id` alone or `post_id` alone. `favorite_id` is a single-column candidate key. No partial dependency exists.
- **3NF/BCNF:** Both nontrivial determinants are candidate keys, so every determinant is a superkey. No transitive user/profile or post/title attributes are copied into the association. It meets BCNF under these dependencies.

## Steve Conger views and live dashboard

`vw_listing_analytics` calculates active counts and current average/minimum/maximum amounts by city, district, and post type. `vw_platform_kpis` calculates active listing counts, seeker/offer counts, active cities, and the current average amount. These are views, not stored calculated columns; each API dashboard read recomputes against committed base-table state. Alembic revision 0003 and the standalone DDL create the same views. The HTML dashboard calls `GET /analytics/dashboard` and renders current view data.

## PostgreSQL integrity, concurrency, and transactions

- `database_errors.commit_or_raise_http` handles driver SQLSTATE `23505` as duplicate/unique conflict and `23503` as FK conflict; the transaction is rolled back before returning HTTP 409. PostgreSQL uses SQLSTATEs in place of MySQL numeric codes 1062/1451/1452.
- Favorite creation obtains `SELECT ... FOR UPDATE` on the target listing row and retains that lock through insert/commit. A concurrent delete/favorite against the same listing waits; after the lock is acquired the endpoint rechecks whether the listing is active. The unique `(user_id, post_id)` constraint remains the final duplicate guard.
- Post creation and subtype row insertion occur in one SQLAlchemy transaction. The deferred subtype trigger validates the complete cross-table state at commit. Deleting a post cascades its dependent subtype, image, favorite, and conversation rows; messages cascade through conversations.

## Business-rule traceability matrix

| Rule | Database/API enforcement |
|---|---|
| BR-01 A user email is unique | `users.email UNIQUE`; `/auth/register` lowercases input and returns a conflict for existing email. |
| BR-02 Every listing has one valid author | `roommate_posts.author_user_id → users.user_id ON DELETE CASCADE`; auth required for creation. |
| BR-03 Listing type is one of the supported values | `roommate_posts.post_type` check in standalone DDL; Pydantic `PostType` enum. |
| BR-04 A seeker listing has budget and seeker preferences only | API `PostCreate` validator plus deferred subtype constraint trigger and `seeker_lifestyles` PK/FK. |
| BR-05 An offer listing has monthly share and household rules only | API `PostCreate` validator plus deferred trigger and `household_rules` PK/FK. |
| BR-06 Preference values use known categories | `CHECK` constraints on sleep, cleanliness, and guest frequency; typed Pydantic enums. |
| BR-07 A favorite is unique for each member/listing pair | `uq_favorite_user_post`; API checks first; row lock serializes writes against deletion. |
| BR-08 A conversation starter has at most one conversation per listing | `uq_conversation_post_starter`; API reuses an existing row. |
| BR-09 Image object keys cannot collide and each image belongs to a post | `post_images.object_key UNIQUE`, FK cascade, MIME/signature/size validation in upload endpoint. |
| BR-10 A message belongs to a conversation and sender | Two FKs with cascade; API verifies caller is a conversation participant before read/write. |
| BR-11 Only the post owner can change/remove a post | Owner check in `PATCH`/`DELETE`; unauthorized or absent listings return 404. |
| BR-12 Public listing reads do not expose profile introduction | Public `PostDetailOut` excludes profile fields; `/posts/{id}/profile` requires authentication. |
| BR-13 Only active posts appear in public search and analytics | `is_active` predicate in listing query and both analytics views. |
| BR-14 Unique/FK races produce understandable client errors | Commit helper maps PostgreSQL `23505`/`23503` to HTTP 409 and rolls back. |

## KVKK/GDPR data-minimization and legal numbering

The current schema stores email, display name, profile introduction, password hash, and user-generated listing/message text. It has no TCKN, payment-card, bank-account, invoice, or legal-document-number columns. Passwords are hashed; public listing responses omit email and profile introduction; profile details are authenticated. This is a limited technical data-minimization measure, not a full KVKK/GDPR compliance certification. Production deployment still needs a retention/deletion policy, access logging, consent/privacy notice, data-subject request process, and security review.

Gapless sequential legal document numbering is **not applicable** to this product version because HomeMatch does not issue invoices, contracts, receipts, or other numbered legal documents. PostgreSQL sequences are intentionally not used to promise gapless numbers; ordinary sequences can have gaps on rollback. If legal documents are introduced, add a dedicated transactional counter/document table and legal review rather than reusing UUID listing IDs.

## AI Final Audit: consolidated strengths and limitations

### Strengths

- Relational FKs, named unique keys, check constraints, cascades, and a deferred subtype trigger make key business rules durable at the database layer.
- Normalized preference subtypes, association tables, parameterized queries, and ORM transactions support maintainable querying and consistent writes.
- Public/private response models separate public listing data from authenticated profile data.
- Analytics views are live computations rather than cached/static financial columns; a browser UI reads them through a documented API endpoint.
- PostgreSQL SQLSTATE handling returns actionable conflict responses and rolls back failed writes.

### Weaknesses and bottlenecks

- The cross-table deferred trigger and joined subtype model are more complex than ordinary FK/check constraints; developers need migration and transaction discipline.
- The schema's text city/district values permit spelling variants, weakening aggregates and exact matching.
- The two amount columns are nullable/type-dependent; a stricter future schema could use separate listing subtype relations or additional constraints.
- The DB does not encode that a message sender is a conversation participant; authorization is checked in the API, so direct SQL writers could bypass that policy.
- Case-insensitive filters and broad list sorting may need functional/composite indexes after `EXPLAIN (ANALYZE, BUFFERS)` against realistic scale.
- `updated_at` is updated by the ORM, not arbitrary direct SQL writes. Views are read-only summaries and their grouped values are not materialized.
- The generated 52-post seed is synthetic and deterministic; it validates paths but cannot establish market demand, true matching accuracy, or actual ROI.
- No production deployment, privacy-impact review, backup/restore rehearsal, or browser-under-load run is evidenced in this repository audit.

## Four role-based reflection drafts — personalize before submission

These are role-aligned drafts, not statements attributed to named people. Each actual member should add their name, one concrete review/change they made, and their own judgment before including the final PDF.

**BO draft:** “The AI audit helped me distinguish the product's measurable rules from assumptions about market value. The budget and complementary-post workflow has a clear problem/solution hypothesis, while the ROI is not yet proven because we have no observed time or failed-match data. I agree that only the profile fields required for contact should be collected; I would add retention and user deletion policy before a real launch. I reviewed the BR matrix and would validate the business rules with real users before claiming savings.”

**DD draft:** “The AI review correctly identified the JSON preference columns as difficult to constrain and query, which is why the final schema uses one-to-one subtype tables and a deferred trigger. The proof that surrogate-key tables have no partial dependency is straightforward, but the trigger adds operational complexity and needs migration coverage. I would keep the explicit unique/FK rules and evaluate whether the amount fields should become separate typed relations if more listing types are added.”

**AID draft:** “The analytics review made clear that aggregate queries can be syntactically advanced without being decision-useful. The dashboard values come from live views and the seed covers multiple cities, listing types, and rent bands, but the data is synthetic and cannot validate real demand. I would compare query plans on larger data and add time-series measures before using the charts for product decisions. The row lock and unique key provide separate concurrency protections.”

**CED draft:** “The UI review showed that a clean interface matters less than proving each action reaches the database and handles conflicts. The listing flows use the JSON API, and the analytics panel reads PostgreSQL views each time it opens. I would run a complete walkthrough with two real accounts, verify deletion/archive behavior, and confirm the 409 alerts are understandable. Public listing data is separated from the authenticated profile endpoint.”

## Live-defense walkthrough checklist

1. Start with `docker compose up --build`; confirm ports from README and `/health/ready`.
2. Show anonymous search and public details, then register two real users.
3. Create a seeker post and an offer post; edit one, archive/reopen one, then delete one.
4. Add a favorite and start/send a conversation; explain the junction tables and cascade path.
5. Open live analytics and show the view-backed KPIs. Run a query from `03_business_queries.sql`.
6. Explain the 0001 → 0002 → 0003 schema evolution, one normalization proof, `FOR UPDATE`, SQLSTATE mapping, privacy scope, and why legal numbering is out of scope.
7. Each squad member rehearses explaining all sections, not only their assigned role.
