# Database Systems I — Lab 3 Technical Audit

## Scope and findings

- The repository already had a FastAPI/PostgreSQL application, Alembic migrations, Docker Compose, and a static HTML/JS client.
- There was no standalone `/sql` DDL or representative seed dataset. Added `sql/001_schema.sql` and `sql/002_seed.sql`.
- Write endpoints committed directly and did not map PostgreSQL integrity SQLSTATEs to consistent HTTP responses. Added a shared translator for `23505` and `23503`.
- The UI already covered create, list/detail, and activate/deactivate, but lacked edit and permanent delete controls for owned posts. Added both using existing `PATCH` and `DELETE` API contracts.
- Compose published host port 5433 to container port 5433, while PostgreSQL listens on 5432. Corrected the mapping to `5433:5432`.

## Schema and ERD relationships

The final schema is the result of Alembic `0001_initial` followed by `0002_normalize_post_preferences_and_keys`; the standalone SQL files reproduce that final PostgreSQL schema.

```mermaid
erDiagram
  USERS ||--o{ ROOMMATE_POSTS : authors
  ROOMMATE_POSTS ||--o| SEEKER_LIFESTYLES : has_seeker_preferences
  ROOMMATE_POSTS ||--o| HOUSEHOLD_RULES : has_household_rules
  ROOMMATE_POSTS ||--o{ POST_IMAGES : displays
  USERS ||--o{ FAVORITES : saves
  ROOMMATE_POSTS ||--o{ FAVORITES : is_saved
  ROOMMATE_POSTS ||--o{ CONVERSATIONS : discusses
  USERS ||--o{ CONVERSATIONS : starts
  CONVERSATIONS ||--o{ MESSAGES : contains
  USERS ||--o{ MESSAGES : sends
```

`users` stores account/profile data. `roommate_posts` stores common listing attributes; a deferred constraint trigger enforces exactly one matching preference subtype (`seeker_lifestyles` or `household_rules`) for each post. Images, favorites, conversations, and messages are separate child/association tables. Foreign keys cascade on parent deletion. Favorites are unique by `(user_id, post_id)` and conversations by `(post_id, starter_user_id)`.

## 3NF notes

- Every relation has a primary key; non-key attributes describe that row's key. User email and the two association pairs have declared alternate-key uniqueness.
- No list-valued or repeating image/preference/message values are embedded in a post row. These facts are represented by child relations.
- User profile fields depend on `user_id`; listing facts depend on `post_id`; preference facts depend on their subtype `post_id`; message facts depend on `message_id`.
- This removes the original JSON preference columns and avoids update anomalies from repeating preference attributes. Subtype-specific attributes are isolated and one-to-one with a post.
- The subtype rule is enforced by a deferred PostgreSQL constraint trigger because an ordinary FK cannot enforce “exactly one of two subtype rows” across tables.
- This is a practical 3NF assessment under the current functional dependencies. It assumes email is the sole candidate key for users and that no separate address, amenity, or payment domain has been introduced.

## Critical SQL patterns in the application

The application constructs parameterized SQLAlchemy statements; representative SQL equivalents are:

```sql
-- Filter active listings and join photo rows for listing cards.
SELECT p.post_id, p.title, p.city, p.district, i.object_key
FROM roommate_posts AS p
LEFT JOIN post_images AS i ON i.post_id = p.post_id
WHERE p.is_active = TRUE AND p.post_type = :post_type
  AND (:city IS NULL OR p.city ILIKE :city)
ORDER BY p.created_at DESC
LIMIT 100;

-- Count listing supply by city/type; used for reporting/analysis.
SELECT city, post_type, COUNT(*) AS active_listing_count,
       AVG(COALESCE(monthly_share, monthly_budget)) AS avg_monthly_amount
FROM roommate_posts
WHERE is_active = TRUE
GROUP BY city, post_type
ORDER BY city, post_type;

-- Transactional creation: parent plus exactly one preference subtype.
BEGIN;
INSERT INTO roommate_posts (...) VALUES (...);
INSERT INTO seeker_lifestyles (...) VALUES (...);
COMMIT;
```

Production paths also use joins for saved listings and conversations, and transactions through SQLAlchemy `Session.commit()`. PostgreSQL's deferred subtype trigger validates the parent/subtype combination at commit. The GROUP BY example is an audit/report query, not currently an endpoint query.

## AI Final Audit

### Pros

- PostgreSQL keys, unique constraints, foreign keys, cascading deletes, and subtype validation protect integrity independently of the browser.
- Normalized preference and interaction tables support independent querying and avoid duplicated embedded data.
- Named constraints and SQLSTATE-aware API handling make unique and referential conflicts understandable to clients (HTTP 409).
- UUID keys and parameterized ORM statements suit a multi-user web application and reduce accidental key disclosure/payload injection risks.
- Alembic migrations remain the application deployment source of truth; standalone SQL supports classroom inspection and manual lab setup.

### Cons and limits

- The deferred cross-table subtype trigger is more complex than a simple FK/check and needs careful migration review when post types evolve.
- `city` and `district` are free-text fields, so spelling variants weaken filtering and geographic reporting; a normalized location catalog would improve consistency.
- `monthly_budget` and `monthly_share` have type-dependent meanings in the same table, requiring application logic and allowing irrelevant nullable values at the database level.
- `messages.sender_user_id` and conversation membership are independently valid FKs, but the database does not ensure the sender is one of that conversation's participants; the API currently enforces this authorization rule.
- Search uses ordinary indexes; case-insensitive matching and combined filters may need functional/composite indexes after query-plan review at larger scale.
- `updated_at` relies on ORM writes and does not update for out-of-band SQL changes.
- Seed account hashes are intentionally non-login placeholders; register a real account in the UI for authenticated CRUD demonstrations. Seed listings are public and available for browse/matching demonstrations.
