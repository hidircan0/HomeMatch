# HomeMatch
## End-to-End Relational Database Implementation, Refinement, and Live Application

**Database Systems I — Fall 2026**  
**Final Project Report — Lab 3**  
**Department of Computer Engineering**  
**Instructor:** Prof. Mohammed Mohammed KHALIL  
**Lab Supervisor:** Res. Asst. Seyda YONCACI  
**Live defense:** December 14, 2026  
**Submission deadline:** December 14, 2026 at 09:00 AM  
**Course weighting:** Lab 1 (25%) + Lab 2 (25%) + Lab 3 Final (50%)  
**Submission package:** `Squad_XX_FinalReport.pdf` and the GitHub repository

**GitHub repository (configured `origin` remote):** [https://github.com/hidircan0/HomeMatch](https://github.com/hidircan0/HomeMatch)

The repository stores standalone database scripts under `sql/`, the browser client under `frontend/`, and the FastAPI application in `main.py` with modules in `routers/`, `models/`, `schemas/`, and `services/`. The project does not currently contain a literal `/app` directory. Setup and operation instructions are in `README.md`.

### Squad and Engineering Roles

The repository artifacts do not identify the four squad members by name. The role assignments required by the specification are shown below; individual identities and reflection authorship must be confirmed by the squad before submission.

| Member name in supplied artifacts | Required role | Engineering responsibility |
|---|---|---|
| Not identified in repository artifacts | Business Owner (BO) | Business rules, problem–solution fit, traceability, privacy and legal scope |
| Not identified in repository artifacts | Database Designer (DD) | Relational design, constraints, ERD, normalization, DDL and migrations |
| Not identified in repository artifacts | AI Developer (AID) | Seed data, analytics SQL, concurrency analysis and AI system audit |
| Not identified in repository artifacts | Client & Endpoint Developer (CED) | FastAPI endpoints, interactive client, CRUD and database error presentation |

---

## Executive Summary

HomeMatch is a web application for people seeking a room and households offering a room. Its central relational design distinguishes these complementary listing types, stores type-specific living preferences in separate one-to-one relations, and connects users, listings, favorites, conversations, images, and messages through primary and foreign keys. The API is implemented with FastAPI and SQLAlchemy; PostgreSQL 16 is the configured DBMS; Docker Compose starts the database, API, and static client.

The Lab 3 specification names MySQL/InnoDB and MySQL error numbers. The project brief supplied for this implementation states that PostgreSQL was approved by the instructor. The deliverables therefore use PostgreSQL equivalents: SQLSTATE `23505` for unique violations, `23503` for foreign-key violations, and PostgreSQL transactions with `SELECT ... FOR UPDATE`. The SQL files are PostgreSQL-specific and are not represented as MySQL Workbench scripts.

The repository includes a PostgreSQL master DDL, a repeatable fixture seed of 116 rows across users, listings, and preference subtypes, five advanced analytic queries plus view queries, a row-lock demonstration, two dynamic analytics views, and a browser dashboard. The current data is synthetic. It supports functional demonstrations but does not establish market demand, statistical representativeness, matching accuracy, or measured financial return.

## 1. Competitive Differentiation and Problem–Solution Fit

### 1.1 Problem context

General listing boards and spreadsheet-and-chat workflows commonly make users compare free-text posts manually. A person seeking a room and a household offering one may use similar words while expressing incompatible budgets, dates, locations, pet policies, or expectations for shared living. Saves and conversations can also become separated from the original listing. These are workflow risks that HomeMatch is designed to address; this report does not claim that every named competitor lacks a particular feature or cite an unperformed market study.

### 1.2 HomeMatch response

HomeMatch models two explicit listing types: `looking_for_room` and `looking_for_roommate`. Each listing has a normalized row in `roommate_posts`. Seeker preferences are stored in `seeker_lifestyles`; the household's rules are stored in `household_rules`. The application compares complementary post types and calculates a match score using location (30%), rent (30%), lifestyle (25%), and move-in date (15%). Each scored result includes a category breakdown.

The schema addresses concrete data problems:

- **Incompatible offers:** `post_type`, `monthly_budget`, `monthly_share`, `city`, `district`, and `available_from` support filtering and complementary matching.
- **Unstructured lifestyle requirements:** Boolean fields and enumerated preference columns represent smoking, pets, sleep schedule, cleanliness, and guest frequency.
- **Duplicate or orphaned records:** primary keys, unique constraints, and foreign keys reject duplicate associations and references to missing users or listings.
- **Disconnected interactions:** `favorites`, `conversations`, and `messages` retain explicit relationships to users and listings.
- **Unnecessary public exposure:** public listing DTOs omit the user's email and introduction; access to `/posts/{post_id}/profile` requires authentication.

### 1.3 Operational value and ROI

The expected operational benefits are less manual screening of unsuitable listings, more consistent comparison of shared-living preferences, and better preservation of listing context in saved items and conversations. No baseline timing study, failure-cost dataset, conversion cohort, or user study is present in the repository; consequently, a monetary ROI is not claimed.

A future evaluation can measure the following without treating the current synthetic seed as market evidence:

```text
time_saved = (baseline_minutes_per_candidate - platform_minutes_per_candidate)
             × candidates_reviewed

avoided_cost = avoided_failed_moves × measured_average_cost_per_failed_move
```

These quantities must be measured with real users before being reported as realized savings. The product does not calculate a rent split, collect rent, perform tenant screening, or issue legal matching guarantees.

## 2. Database Architecture and Physical Schema

### 2.1 Runtime architecture and source layout

The browser runs plain HTML, CSS, and JavaScript from Nginx. Nginx serves `frontend/` and proxies `/api/*` and `/uploads/*` to FastAPI on the Compose network. FastAPI uses SQLAlchemy sessions and PostgreSQL 16. Alembic revisions `0001_initial`, `0002_normalize`, and `0003_reporting_views` are applied before the API starts. The Compose ports are web `8082`, API `8009`, and PostgreSQL `5433` on the host; the database listens on `5432` inside its container.

The active source tree is organized as follows:

```text
.
├── sql/
│   ├── 01_schema_ddl.sql
│   ├── 02_data_seed.sql
│   ├── 03_business_queries.sql
│   └── 04_concurrency_demo.sql
├── frontend/                 # index.html, app.js, CSS, Nginx proxy
├── routers/                  # auth, posts, me, messaging, analytics, health, translation
├── models/                   # SQLAlchemy entities
├── schemas/                  # Pydantic request/response contracts
├── services/                 # matching and image storage
├── migrations/versions/      # Alembic revisions 0001–0003
├── main.py
├── database.py
├── database_errors.py
├── Dockerfile
├── docker-compose.yml
└── README.md
```

There is no `/app` folder in the current repository; the Docker image copies the root-level FastAPI modules and their package directories into `/app` inside the container. The source and runtime paths are therefore distinct.

### 2.2 Relations, attributes, keys, and constraints

The master DDL is `sql/01_schema_ddl.sql`. It sets the PostgreSQL client encoding to UTF-8 and creates the relations below.

| Relation | Key attributes and representative columns | Integrity and delete behavior |
|---|---|---|
| `users` | `user_id UUID` PK; `email VARCHAR(320)`; `password_hash VARCHAR(255)`; `display_name VARCHAR(80)`; `intro TEXT`; `created_at TIMESTAMPTZ` | Email is unique. Indexed email supports account lookup. Passwords are stored as hashes. |
| `roommate_posts` | `post_id UUID` PK; `author_user_id UUID`; `post_type VARCHAR(32)`; title, description, city, district; `available_from DATE`; `monthly_budget NUMERIC(10,2)`; `monthly_share NUMERIC(10,2)`; room attributes; `is_active BOOLEAN`; timestamps | `author_user_id` references `users.user_id ON DELETE CASCADE`; post type check in standalone DDL; indexes on author, type, city, district, active status. |
| `seeker_lifestyles` | `post_id UUID` PK/FK; `smokes`; `has_pets`; sleep, cleanliness, guest frequency | `post_id` references `roommate_posts.post_id ON DELETE CASCADE`; category checks constrain allowed values. |
| `household_rules` | `post_id UUID` PK/FK; `smoking_allowed`; `pets_allowed`; sleep, cleanliness, guest frequency | `post_id` references `roommate_posts.post_id ON DELETE CASCADE`; category checks constrain allowed values. |
| `post_images` | `image_id UUID` PK; `post_id UUID`; `object_key VARCHAR(500)`; `content_type VARCHAR(80)`; `created_at` | Post FK cascades. `object_key` is unique; post ID is indexed. |
| `favorites` | `favorite_id UUID` PK; `user_id UUID`; `post_id UUID`; `created_at` | User and post FKs cascade; `uq_favorite_user_post UNIQUE(user_id, post_id)` prevents duplicate saves. Both FKs are indexed. |
| `conversations` | `conversation_id UUID` PK; `post_id UUID`; `starter_user_id UUID`; `created_at` | Post and starter FKs cascade; `uq_conversation_post_starter UNIQUE(post_id, starter_user_id)` allows one starter conversation per post. Both FKs are indexed. |
| `messages` | `message_id UUID` PK; `conversation_id UUID`; `sender_user_id UUID`; `body TEXT`; `created_at` | Conversation and sender FKs cascade; both FKs are indexed. |

`roommate_posts.post_type` has the values `looking_for_room` and `looking_for_roommate`. `seeker_lifestyles.sleep_schedule` and `household_rules.sleep_schedule` allow `early`, `night_owl`, or `flexible`; cleanliness allows `tidy`, `average`, or `relaxed`; guest frequency allows `rare`, `sometimes`, or `often`.

The PostgreSQL function `enforce_post_preference_subtype()` is called by deferred constraint triggers `ct_post_preference_from_post`, `ct_post_preference_from_seeker`, and `ct_post_preference_from_household`. At transaction commit, it requires a seeker post to have exactly a `seeker_lifestyles` row and an offer post to have exactly a `household_rules` row. This cross-table rule cannot be expressed by a simple foreign key alone.

#### Migration/DDL parity note

The standalone DDL contains a `CHECK` constraint on `roommate_posts.post_type` and server defaults for `utilities_note` and `is_active`. Those details are not all declared equivalently in the historical Alembic revisions. The API validates the post type and supplies the application defaults, but the deployed database must be inspected after migrations before claiming that its physical constraints match every line of the standalone script. The typed ERD below describes the intended standalone schema and the migrated relation structure; a schema diff is required for a literal 100% live-database parity claim.

### 2.3 Crow's Foot ERD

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

`favorites` is the explicit association relation between `users` and `roommate_posts`. `conversations` connects a starter and a post, while `messages` are children of a conversation. The diagram shows each preference subtype as individually optional one-to-one; the deferred trigger makes the combined rule exactly one applicable subtype per committed post. Child data cascades when its owning user, listing, or conversation is deleted.

## 3. Normalization Proofs

Let `X → Y` denote a functional dependency. Candidate keys and dependencies below follow the declared keys and business rules, not accidental values in the seed.

### 3.1 `users`

Relation: `U(user_id, email, password_hash, display_name, intro, created_at)`.

Candidate keys are `{user_id}` and `{email}` because `user_id` is the primary key and `email` is unique. The principal dependencies are:

```text
user_id → email, password_hash, display_name, intro, created_at
email → user_id, password_hash, display_name, intro, created_at
```

- **1NF:** Each attribute contains a single database value. Profile fields are not represented as repeating groups or arrays.
- **2NF:** Every candidate key is a single attribute; a non-key attribute cannot depend on a proper subset of a key.
- **3NF:** Each non-trivial determinant is a candidate key. User profile details are not redundantly copied into posts or messages. Under these FDs, the relation also satisfies BCNF.

### 3.2 `roommate_posts`

Relation: `P(post_id, author_user_id, post_type, title, description, city, district, available_from, monthly_budget, monthly_share, room_type, total_roommates, utilities_note, is_active, created_at, updated_at)`.

Candidate key: `{post_id}`. `author_user_id` is a foreign key, not a key, because one user can author multiple posts. The principal dependency is:

```text
post_id → author_user_id, post_type, title, description, city, district,
          available_from, monthly_budget, monthly_share, room_type,
          total_roommates, utilities_note, is_active, created_at, updated_at
```

- **1NF:** Every stored column is scalar. Images and lifestyle attributes are represented in child relations rather than repeating groups.
- **2NF:** The candidate key is a single UUID, so there can be no partial dependency on a proper subset of that key.
- **3NF:** No non-key attribute determines another non-key attribute under the stated business rules. Author names and emails are looked up through `author_user_id`; they are not duplicated in a post. Subtype details are separate. Therefore `post_id` is the determinant and a superkey for every non-trivial dependency; the relation satisfies BCNF under these dependencies.

`monthly_budget` and `monthly_share` have type-dependent meanings and are nullable. This is a semantic modeling limitation, not a transitive dependency. Separate seeker and offer base relations could remove the conditional columns if the listing model expands.

### 3.3 `favorites`

Relation: `F(favorite_id, user_id, post_id, created_at)` with `UNIQUE(user_id, post_id)`.

Candidate keys: `{favorite_id}` and `{user_id, post_id}`. Dependencies:

```text
favorite_id → user_id, post_id, created_at
(user_id, post_id) → favorite_id, created_at
```

- **1NF:** Each row records one user–post association; there are no embedded lists.
- **2NF:** `created_at` depends on the entire composite alternate key, not on `user_id` or `post_id` separately. `favorite_id` is also a single-attribute candidate key.
- **3NF/BCNF:** Both non-trivial determinants are candidate keys and therefore superkeys. User and post descriptive attributes are not duplicated in the association. The relation satisfies BCNF under the declared dependencies.

## 4. Schema Evolution Since Earlier Milestones

The repository no longer contains the earlier Lab 2 report or ERD artifacts. This changelog therefore records only repository-verifiable evolution and does not invent missing Lab 1 feedback.

| Evidence | Earlier design | Change and technical effect |
|---|---|---|
| Alembic `0001_initial.py` | The initial MVP stored seeker and household preferences as JSON columns on `roommate_posts` and used generic `id` column names. | Created the baseline user, post, image, favorite, conversation, and message relations with PKs, FKs, cascade rules, and pair uniqueness for favorites/conversations. |
| Alembic `0002_normalize_post_preferences_and_keys.py` | Preference data was embedded; the database did not independently enforce a valid post subtype combination. | Renamed IDs to entity-specific key names; migrated preferences into `seeker_lifestyles` and `household_rules`; added enum-value checks; introduced deferred subtype constraint triggers; removed the original JSON columns. |
| Alembic `0003_reporting_views.py` | No reusable live reporting views. | Added `vw_listing_analytics` and `vw_platform_kpis` for dashboard reads without storing calculated totals. |
| Lab 3 API error handling | Write commits did not consistently translate PostgreSQL integrity errors. | `database_errors.commit_or_raise_http()` rolls back and maps SQLSTATE `23505` and `23503` to HTTP 409 responses. |
| Lab 3 concurrency | Favorite creation used a read-then-insert path without a parent-row lock. | `/me/favorites/{post_id}` now locks the listing row with `FOR UPDATE` through the insert/commit; `uq_favorite_user_post` remains the database duplicate guard. |
| Lab 3 frontend/deployment | Owned listing edit/delete controls and a live view dashboard were missing; Nginx pointed at API port 8000 while Uvicorn uses 8009. | Added listing edit/delete/archive controls and analytics dashboard; corrected the API/upload proxy port and included `database_errors.py` in the API image. |

The standalone DDL, seed, and query scripts are named `01_schema_ddl.sql`, `02_data_seed.sql`, and `03_business_queries.sql` to match the specification. `04_concurrency_demo.sql` provides the row-lock transaction example. The prior approval for PostgreSQL is recorded in the project brief; the squad should retain the instructor's approval evidence with its submission.

## 5. Seed Data and Data Quality

`sql/02_data_seed.sql` is deterministic and idempotent through fixed fixture UUIDs and `ON CONFLICT DO NOTHING`. It creates 12 seed users, 52 posts, and 52 matching subtype rows: 116 rows across these three core entity groups. The listings cover Istanbul, Ankara, Izmir, and Bursa, both post types, varied move-in dates and monthly amounts, and different preference combinations. Fifteen seeker posts and fifteen offer posts are generated by PL/pgSQL `DO` blocks with `FOR` loops; the remaining 22 posts are explicit scenarios.

Seed account password hashes are intentionally unusable. They support public browsing but are not login credentials; create real accounts through `/auth/register` for authenticated CRUD demonstrations. The seed does not create image files, favorites, conversations, or messages. Those tables become populated through application operations. The generated amounts and categories are coherent for demonstrations but have not been calibrated against a real housing-market dataset; the sample is not claimed to be statistically representative.

## 6. Advanced SQL, Application Integration, and Concurrency

### 6.1 Advanced analytic queries

The following queries are the five core queries from `sql/03_business_queries.sql`; they exercise joins, grouped aggregates, CTEs, window functions, ranking, and percentile calculations.

#### Query 1 — monthly supply ranking and city comparison

```sql
WITH monthly_supply AS (
  SELECT date_trunc('month', p.available_from)::date AS move_in_month,
         p.city, p.post_type, COUNT(*) AS listing_count,
         ROUND(AVG(COALESCE(p.monthly_share, p.monthly_budget)), 2) AS avg_amount
  FROM roommate_posts p
  WHERE p.is_active
  GROUP BY date_trunc('month', p.available_from)::date, p.city, p.post_type
)
SELECT move_in_month, city, post_type, listing_count, avg_amount,
       RANK() OVER (PARTITION BY move_in_month, post_type ORDER BY listing_count DESC) AS supply_rank,
       ROUND(avg_amount - AVG(avg_amount) OVER (PARTITION BY city), 2) AS delta_from_city_avg
FROM monthly_supply
ORDER BY move_in_month, post_type, supply_rank, city;
```

#### Query 2 — complementary listing candidates with rent and pet compatibility

```sql
SELECT seeker.post_id AS seeker_post_id, seeker.title AS seeker_title,
       offer.post_id AS offer_post_id, offer.title AS offer_title,
       seeker.city, seeker.district,
       seeker.monthly_budget AS seeker_budget, offer.monthly_share AS requested_share,
       seeker.monthly_budget - offer.monthly_share AS remaining_budget,
       sl.has_pets, hr.pets_allowed, sl.sleep_schedule AS seeker_schedule,
       hr.sleep_schedule AS household_schedule
FROM roommate_posts seeker
JOIN seeker_lifestyles sl ON sl.post_id = seeker.post_id
JOIN roommate_posts offer
  ON offer.city = seeker.city AND offer.district = seeker.district
 AND offer.post_type = 'looking_for_roommate' AND offer.is_active
JOIN household_rules hr ON hr.post_id = offer.post_id
WHERE seeker.post_type = 'looking_for_room' AND seeker.is_active
  AND offer.monthly_share <= seeker.monthly_budget
  AND (NOT sl.has_pets OR hr.pets_allowed)
ORDER BY remaining_budget DESC, seeker.created_at DESC;
```

#### Query 3 — engagement funnel with CTEs and outer joins

```sql
WITH favorite_counts AS (
  SELECT post_id, COUNT(*) AS favorites FROM favorites GROUP BY post_id
), conversation_counts AS (
  SELECT post_id, COUNT(*) AS conversations FROM conversations GROUP BY post_id
), message_counts AS (
  SELECT c.post_id, COUNT(m.message_id) AS messages
  FROM conversations c LEFT JOIN messages m ON m.conversation_id = c.conversation_id
  GROUP BY c.post_id
)
SELECT p.city, p.post_type, COUNT(*) AS active_posts,
       SUM(COALESCE(f.favorites,0)) AS favorites,
       SUM(COALESCE(c.conversations,0)) AS conversations,
       SUM(COALESCE(m.messages,0)) AS messages,
       ROUND(AVG(COALESCE(f.favorites,0)),2) AS avg_favorites_per_post
FROM roommate_posts p
LEFT JOIN favorite_counts f ON f.post_id = p.post_id
LEFT JOIN conversation_counts c ON c.post_id = p.post_id
LEFT JOIN message_counts m ON m.post_id = p.post_id
WHERE p.is_active
GROUP BY p.city, p.post_type
ORDER BY conversations DESC, favorites DESC;
```

#### Query 4 — daily message activity and rolling seven-day window

```sql
WITH daily_messages AS (
  SELECT sender_user_id, created_at::date AS message_day, COUNT(*) AS sent_count
  FROM messages
  GROUP BY sender_user_id, created_at::date
)
SELECT u.display_name, d.message_day, d.sent_count,
       LAG(d.message_day) OVER (PARTITION BY d.sender_user_id ORDER BY d.message_day) AS previous_active_day,
       SUM(d.sent_count) OVER (
         PARTITION BY d.sender_user_id ORDER BY d.message_day
         RANGE BETWEEN INTERVAL '6 days' PRECEDING AND CURRENT ROW
       ) AS rolling_7_day_messages
FROM daily_messages d
JOIN users u ON u.user_id = d.sender_user_id
ORDER BY u.display_name, d.message_day DESC;
```

#### Query 5 — city-level conversion, median, and engagement ranking

```sql
WITH per_post AS (
  SELECT p.post_id, p.city, p.post_type,
         COUNT(DISTINCT f.favorite_id) AS favorite_count,
         COUNT(DISTINCT c.conversation_id) AS conversation_count
  FROM roommate_posts p
  LEFT JOIN favorites f ON f.post_id = p.post_id
  LEFT JOIN conversations c ON c.post_id = p.post_id
  WHERE p.is_active
  GROUP BY p.post_id, p.city, p.post_type
)
SELECT city, post_type, COUNT(*) AS listing_count,
       SUM(favorite_count) AS favorites, SUM(conversation_count) AS conversations,
       ROUND(100.0 * SUM(conversation_count) / NULLIF(SUM(favorite_count),0),2) AS conversation_per_favorite_pct,
       PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY favorite_count) AS median_favorites,
       DENSE_RANK() OVER (PARTITION BY post_type ORDER BY SUM(conversation_count) DESC) AS engagement_rank
FROM per_post
GROUP BY city, post_type
ORDER BY post_type, engagement_rank, city;
```

Query 6 in the same file reads `vw_platform_kpis` and `vw_listing_analytics`. The application dashboard runs those view reads on each open; it does not use in-memory or mock JSON data.

### 6.2 SQL-backed dashboard views

`vw_listing_analytics` groups active posts by `city`, `district`, and `post_type`, calculating `active_listing_count`, average monthly amount, minimum, and maximum. `vw_platform_kpis` calculates active, seeker, and offer counts, distinct active cities, and average monthly amount. Both are ordinary PostgreSQL views, so aggregate values are recomputed against current committed base rows at query time.

The public endpoint `GET /analytics/dashboard` selects the KPI row from `vw_platform_kpis` and the grouped data from `vw_listing_analytics`. `frontend/app.js` renders those results as KPI cards and bars in the Live Analytics dialog. The dashboard button is part of the browser client.

### 6.3 Transaction and MVCC concurrency control

PostgreSQL MVCC gives each statement a snapshot of committed row versions. A read-then-insert alone is not sufficient to serialize two simultaneous operations: both transactions could observe that a favorite is absent. In `routers/me.py`, favorite creation first selects the target `roommate_posts` row with SQLAlchemy `.with_for_update()`. PostgreSQL takes a row-level lock and holds it through `commit_or_raise_http(db)`. A competing favorite or delete against that listing must wait; after obtaining the lock the request validates that the listing still exists and is active. `uq_favorite_user_post` remains a second integrity guard against duplicate associations.

The executable example in `sql/04_concurrency_demo.sql` accepts `post_id`, `user_id`, and `favorite_id` via `psql` variables. It begins a transaction, selects the active listing `FOR UPDATE`, inserts the favorite with `ON CONFLICT (user_id, post_id) DO NOTHING`, and commits. It is written for PostgreSQL, the approved DBMS variant, not InnoDB.

Post creation and preference-subtype insertion are committed in one SQLAlchemy transaction. The deferred subtype triggers validate the final parent/subtype state at commit. Failed writes are rolled back. Parent deletions cascade through dependent rows according to foreign-key definitions.

### 6.4 PostgreSQL exception mapping

`database_errors.commit_or_raise_http(db)` catches SQLAlchemy `IntegrityError`, rolls back, and inspects the driver's `sqlstate` or `pgcode`:

| PostgreSQL SQLSTATE | Meaning | API result |
|---|---|---|
| `23505` | `unique_violation` | HTTP 409 with a user-readable duplicate/unique conflict message |
| `23503` | `foreign_key_violation` | HTTP 409 with a user-readable relationship conflict message |

This is the project's PostgreSQL mapping for the MySQL 1062 and 1451/1452 rubric cases. Registration performs an early email lookup and the database unique constraint handles concurrent duplicate registrations. The API checks referenced records in normal flows; the FK mapping remains important for races and other constraint-protected writes.

### 6.5 FastAPI endpoints and CRUD lifecycle

FastAPI registers routers from `main.py`; the OpenAPI contract is available at `/openapi.json` and `/docs`.

| Method and endpoint | Access | Function |
|---|---|---|
| `GET /health`, `GET /health/ready` | Public | Process and database readiness |
| `POST /auth/register`, `POST /auth/login` | Public | Create an account or issue a bearer token |
| `GET /auth/me`, `PATCH /auth/me`, `PATCH /auth/me/password` | Authenticated | Read/update profile and change password |
| `GET /posts` | Public | Read/filter active listing cards |
| `POST /posts` | Authenticated | Create a seeker or household-offer listing |
| `GET /posts/{post_id}` | Public | Read public listing details |
| `GET /posts/{post_id}/profile` | Authenticated | Read listing plus author's profile introduction |
| `PATCH /posts/{post_id}` | Owner | Update editable fields or toggle `is_active` (archive/reopen) |
| `DELETE /posts/{post_id}` | Owner | Delete listing; dependent relational rows cascade |
| `POST /posts/{post_id}/images`, `DELETE /posts/{post_id}/images/{image_id}` | Owner | Add/remove image records and files |
| `GET /posts/{post_id}/matches` | Owner | Return ranked complementary posts |
| `GET /me/posts`, `GET /me/favorites` | Authenticated | Read owned listings and saved listings |
| `PUT /me/favorites/{post_id}`, `DELETE /me/favorites/{post_id}` | Authenticated | Create/remove a favorite |
| `POST /posts/{post_id}/conversations` | Authenticated | Start or reuse a post conversation |
| `GET /me/conversations` | Authenticated | Read the member's conversations |
| `GET /conversations/{conversation_id}/messages`, `POST /conversations/{conversation_id}/messages` | Participants | Read/send messages after participant validation |
| `GET /analytics/dashboard` | Public | Read live analytics views |
| `POST /translate` | Public | Translate supported listing text |

The browser implements create, read, update, delete, and archive/reopen for a member's listings. Search and listing detail are public. Favorites, profile data, matching, and messaging require authentication. Image upload is limited by the API to five JPEG/PNG/WebP images per post and 10 MB per file. All normal application writes use the relational database through SQLAlchemy sessions.

## 7. Business Rules and Traceability

| Rule | Database/application evidence |
|---|---|
| BR-01: Each account has a unique email. | `users.email` unique; registration lowercases the email and handles a concurrent unique violation. |
| BR-02: Each post has one existing author. | `roommate_posts.author_user_id → users.user_id ON DELETE CASCADE`; post creation requires authentication. |
| BR-03: A post uses a supported post type. | `PostType` enum in Pydantic/SQLAlchemy; standalone DDL `CHECK` on `roommate_posts.post_type`. |
| BR-04: A seeker post has seeker-only data. | `monthly_budget`, `seeker_lifestyles`; `PostCreate` validation and deferred subtype triggers. |
| BR-05: An offer post has offer-only data. | `monthly_share`, `household_rules`; `PostCreate` validation and deferred subtype triggers. |
| BR-06: Preference categories are restricted. | Category `CHECK` constraints in the standalone DDL; Alembic names are `ck_seeker_sleep_schedule`, `ck_seeker_cleanliness`, `ck_seeker_guest_frequency`, and the corresponding `ck_household_*` constraints; typed request enums. |
| BR-07: A user can save a listing only once. | `uq_favorite_user_post`; favorite creation row lock and `ON CONFLICT` guard in the SQL demo. |
| BR-08: A starter has one conversation per post. | `uq_conversation_post_starter`; endpoint reuses an existing conversation. |
| BR-09: Each image object key is unique and attached to a real post. | `post_images.object_key UNIQUE`; image `post_id` FK; MIME signature, type, count, and size validation. |
| BR-10: Each message references an existing conversation and sender. | `messages.conversation_id` and `sender_user_id` FKs with cascades. |
| BR-11: Only the owner modifies or deletes their post. | Owner comparison in `PATCH` and `DELETE /posts/{post_id}`; otherwise returns 404. |
| BR-12: Only conversation participants read or send messages. | `_require_participant()` authorization check in `routers/messaging.py`. |
| BR-13: Public listing reads omit private profile fields. | `PublicPostOut`/`PostDetailOut` do not expose email or introduction; profile route requires a bearer token. |
| BR-14: Public search and aggregate views exclude archived posts. | `is_active = TRUE` filter in `list_posts`, `vw_listing_analytics`, and KPI calculations. |
| BR-15: Constraint conflicts return stable client errors. | `database_errors.commit_or_raise_http()` maps `23505`/`23503` to HTTP 409 and rolls back. |

## 8. Privacy, KVKK/GDPR Scope, and Sequential Numbering

The schema stores email, display name, profile introduction, password hashes, user-generated listing content, and messages. It has no TCKN, payment-card, bank-account, invoice, contract, or legal-document-number fields. Public listing DTOs omit email and profile introduction. Profile introductions are exposed only through an authenticated route. Passwords are hashed; the API does not return `password_hash` in user responses.

These measures support data minimization but do not constitute a legal compliance certification. A production service would need a documented retention schedule, user deletion/export process, privacy notice and lawful basis, access/audit logs, incident response, and a security/privacy review. Since no TCKN or card data is collected, there is no TCKN/card field requiring masking in this schema; such data should not be introduced without a documented requirement and security design.

Gapless sequential legal document numbering is not applicable to the present product because HomeMatch does not issue invoices, receipts, contracts, or numbered legal documents. Listing and user IDs are UUIDs, not legal sequence numbers. PostgreSQL sequences can leave gaps after aborted transactions; the application does not claim gaplessness. If legal documents become a product feature, they require a separate transactional counter/document design and legal review.

## 9. AI Final System Audit

The audit reviewed `sql/01_schema_ddl.sql`, the Alembic history, SQLAlchemy models, API routes, error mapping, analytics views, query scripts, and browser client.

### 9.1 Strengths

1. **Database-enforced integrity:** UUID primary keys, foreign keys, cascades, unique keys, category checks, and deferred subtype triggers preserve relational rules outside the browser.
2. **Reduced update anomalies:** Preference details, images, favorites, conversations, and messages are stored in dedicated relations rather than repeated in a post row.
3. **Parameterized access:** Application data access uses SQLAlchemy expressions and bound values, limiting hand-built SQL injection paths.
4. **Transactional writes:** SQLAlchemy commits parent and dependent rows together; failed integrity writes are rolled back before an HTTP response is returned.
5. **Concurrency protection:** The favorite flow locks a parent listing row and retains the unique pair constraint as a second guard.
6. **Live analytics:** Ordinary views calculate current totals and amount summaries when queried; the browser reads the views through a FastAPI endpoint.
7. **Privacy separation:** Public post representations omit the account email and profile introduction, while profile reads require authentication.
8. **Explicit many-to-many modeling:** `favorites` and `conversations` represent association relationships with keys and uniqueness rather than unresolved repeated fields.

### 9.2 Weaknesses and bottlenecks

1. **Standalone DDL/Alembic drift:** The standalone DDL includes a post-type check and some server defaults that are not equivalently declared in the current historical migrations. The physical database should be introspected and the migration chain aligned before claiming exact parity.
2. **Cross-table subtype complexity:** Deferred triggers are more difficult to understand and evolve than local checks. Changes to post types must update the trigger, migrations, validation, and seed together.
3. **Free-text geography:** `city` and `district` admit spelling variants, weakening exact matching and aggregates. A controlled location relation could improve consistency.
4. **Type-dependent amount fields:** `monthly_budget` and `monthly_share` coexist as nullable columns. The application interprets which one applies based on `post_type`; a future typed relation could make invalid combinations harder to represent.
5. **Authorization partly resides in the API:** Foreign keys validate that the sender and conversation exist, but the database does not ensure that the sender participates in that conversation. Direct SQL writers could bypass the API authorization policy.
6. **Index strategy requires workload evidence:** Existing indexes support common equality filters, but case-insensitive matching and compound sort/filter paths should be evaluated with `EXPLAIN (ANALYZE, BUFFERS)` on a larger realistic dataset.
7. **Synthetic analytics:** The deterministic 52-listing fixture exercises the paths but does not prove market demand, representative price distributions, match quality, or realized ROI.
8. **Metric interpretation:** Query 1's city delta is the mean of grouped month/type averages, not a listing-weighted city average. Query 5's conversation-to-favorite ratio is an activity ratio rather than a true user conversion rate because the schema does not attribute each conversation to a favorite event.
9. **Limited legal controls:** No retention workflow, data-subject request mechanism, or documented consent/privacy lifecycle is implemented. Current PII minimization is not a certification.
10. **Operational evidence:** Repository inspection and static checks cannot establish successful live startup, browser walkthrough, backup/restore, or concurrent-load behavior. Those require a defense-day run against the actual database.

## 10. Individual Role Reflections on the AI Audit

The following four one-paragraph reflections evaluate the AI audit through the required role perspectives. Since the repository contains no member roster, they are role-based drafts rather than attributed statements from identifiable students. The assigned member should confirm that the paragraph reflects their own judgment before submission.

### Business Owner (BO)

From the Business Owner perspective, the audit usefully separated the platform's measurable business rules from assumptions about market value. Complementary seeker and offer listings, budget checks, and structured lifestyle preferences provide a plausible response to the friction of manually comparing posts, while the absence of observed user timing and failed-move cost data means that no financial return can yet be claimed. The privacy review is also relevant to business risk: the present product avoids collecting TCKN and card data, but a real launch would still require retention, user-request, and privacy-notice processes. I would treat the traceability matrix as a basis for user validation and would not describe estimated workflow savings as realized ROI.

### Database Designer (DD)

From the Database Designer perspective, the strongest design improvement is the migration from embedded preference JSON to `seeker_lifestyles` and `household_rules`, together with primary/foreign keys and a deferred trigger that enforces the correct subtype at commit. The normalization proofs are persuasive under the stated functional dependencies, although the nullable, type-dependent budget fields remain a modeling compromise. The AI audit also identified a material verification task: the standalone DDL and Alembic history should be compared against the deployed PostgreSQL catalog because the DDL declares additional checks/defaults. I would preserve the named association constraints and cascades while testing each migration path before claiming exact ERD parity.

### AI Developer (AID)

From the AI Developer perspective, the five SQL analyses demonstrate CTEs, joins, grouped metrics, window functions, and percentile calculations, while the seed data exercises both listing types across several cities. The audit correctly warns that deterministic synthetic fixtures are suitable for functional demonstrations but cannot establish statistically valid housing-market distributions or validate the match score. The live views make dashboard totals current, but their city-level summaries should be interpreted as descriptive metrics. I would evaluate query plans on a larger, privacy-safe dataset and measure actual interaction outcomes before using the analytics to recommend product changes.

### Client & Endpoint Developer (CED)

From the Client & Endpoint Developer perspective, the audit confirms that the interface uses FastAPI JSON endpoints and that owned listings support creation, reading, editing, archival, and deletion. It also highlights why a successful implementation must demonstrate more than a polished screen: the browser should be walked through with two real accounts, and constraint failures should be shown as understandable HTTP 409 alerts. The analytics panel reads the PostgreSQL views through `/analytics/dashboard`, while public listing DTOs remain separate from authenticated profile data. I would verify the live Compose flow and cross-check error handling and authorization in the browser before the oral defense.

## 11. Rubric Mapping and Evaluation Evidence

| Evaluation dimension | Lead role | Weight | Evidence in this report/repository | Evidence status |
|---|---|---:|---|---|
| Competitive Differentiation & Evolution Log | BO / All | 10 | Sections 1 and 4; migration revisions and product workflow analysis | Product hypothesis documented; historic Lab 1/2 feedback and measured ROI are not in repository evidence. |
| Physical ERD & Schema Normalization | DD | 15 | Sections 2 and 3; `sql/01_schema_ddl.sql` | Typed ERD and three proofs included; final live catalog comparison remains necessary because DDL/migration defaults/checks differ. |
| Executable SQL Scripts 01 & 02 | DD / AID | 15 | `sql/01_schema_ddl.sql`, `sql/02_data_seed.sql` | PostgreSQL approved variant; not MySQL Workbench syntax. Seed creates 116 rows over core entities; statistical representativeness is not established. |
| Advanced SQL Queries & Concurrency 03 | AID | 10 | Section 6; `sql/03_business_queries.sql`, `sql/04_concurrency_demo.sql` | Five advanced queries plus view queries; PostgreSQL row-lock transaction implemented. |
| AI Final System Audit & Four Reflections | AID / All | 10 | Sections 9 and 10 | Pros/cons and four role paragraphs included; actual members must verify and own the reflections. |
| Interactive Application & CRUD | CED | 15 | Section 6.5; `frontend/`, `routers/`, `main.py` | API/UI flows are present; live demonstration remains an operational verification. |
| Traceability & Legal Compliance | BO | 10 | Sections 7 and 8 | BR-01 through BR-15 mapped; sensitive identifiers/payment/legal documents are not in scope; gapless numbering is not applicable. |
| Live Defense & Individual Q&A | All | 15 | Defense walkthrough and technical evidence throughout | Individual understanding cannot be inferred from a repository; every member must rehearse the whole system. |
| **Total** | — | **100** | — | Lab 3 contributes 50% of the overall course grade, per specification. |

### Immediate deductions to avoid

| Specification violation | Immediate deduction |
|---|---:|
| A member cannot answer because a section belonged to a teammate | 10–15 points per student |
| `01_schema_ddl.sql` fails syntax or foreign-key creation in MySQL Workbench | 15 points; the project uses the previously approved PostgreSQL variant, so retain approval evidence |
| Application is fake/disconnected and uses mock JSON or in-memory data instead of the live database | 20 points |
| GitHub repository is missing or README setup instructions are nonfunctional | 10 points |
| M:N relationship lacks an explicit junction table | 10 points; HomeMatch uses explicit association relations |

## 12. Setup and Defense Procedure

The README's standard setup is:

```sh
cp .env.example .env
docker compose up --build
```

The web client is at `http://localhost:8082`, the API at `http://localhost:8009`, API documentation at `/docs`, and the PostgreSQL host port is `5433`. Compose runs Alembic migrations before launching the API. The standalone DDL and Alembic migrations are alternative initialization paths and must not be run against the same already-initialized database. To add fixtures to a Compose-initialized database, the README uses `sql/02_data_seed.sql` only.

The report package is a single PDF named `Squad_XX_FinalReport.pdf` with the repository link on page one. Submission is due through Google Classroom on December 14, 2026 at 09:00 AM. The ten-minute presentation protocol is five minutes for market/problem fit, schema evolution, ERD, selected queries, and live CRUD; the remaining five minutes are for spontaneous individual questions. A practical demonstration sequence is anonymous search, account registration, seeker and offer creation, listing update and archive/delete, favorite and conversation operations, live dashboard refresh, and an explanation of the locking/error paths.

## Conclusion

HomeMatch provides a coherent PostgreSQL-based roommate-listing system whose relational schema, API, and browser client are linked through actual SQLAlchemy-backed data access. Its core strengths are normalized preferences, explicit association tables, constraint-aware writes, transactional locking, and view-backed reporting. The principal qualifications are the MySQL-to-PostgreSQL specification variance, the need to verify standalone DDL against the deployed Alembic schema, the synthetic nature of the seed, and the evidence still needed for member identities, individual reflection authorship, public repository access, and a live oral-defense walkthrough.
