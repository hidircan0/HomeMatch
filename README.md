# HomeMatch

HomeMatch helps people find a compatible flatmate. There is no landlord role: any member can post that they are looking for a room, looking for a flatmate, or both.

## Architecture

```mermaid
flowchart LR
    Guest[Guest or member] --> Web[Responsive web client\nTurkish / English]
    Web -->|JSON over /api| API[FastAPI]
    API --> Auth[Accounts and access control]
    API --> Posts[Roommate posts and matching]
    API --> Chat[Favorites and messages]
    API --> DB[(PostgreSQL 16)]
    API --> Uploads[(Local persistent image storage)]
    Web -->|Public listing images| ObjectStore
```

```mermaid
flowchart LR
    Searcher["Ev arıyorum\nseeks a room"] -->|complementary match| Offer["Ev arkadaşı arıyorum\nopens a room in a shared home"]
    Offer -->|person's monthly share| Searcher
    Searcher -->|member-only conversation| Offer
```

The web client is plain HTML, CSS, and JavaScript. Nginx serves it and proxies `/api/*` to FastAPI. FastAPI publishes the JSON/OpenAPI contract at `/openapi.json` and `/docs`.

## Run with Docker Compose

Requirements: Docker Engine and the Docker Compose plugin.

```sh
cp .env.example .env
docker compose up --build
```

- Web app: <http://localhost:8082>
- API: <http://localhost:8009>
- API docs: <http://localhost:8009/docs>
- OpenAPI JSON: <http://localhost:8009/openapi.json>
- PostgreSQL: `localhost:5433`

The API waits for PostgreSQL, then applies Alembic migrations before starting. PostgreSQL data and uploaded images persist in named Docker volumes. Stop containers with `docker compose down`; remove local database and images with `docker compose down --volumes`.

PostgreSQL is available on host port `5433` (container port `5432`). The API uses the internal Compose connection. The web app supports listing create, read, update, delete, and active/inactive status changes after signing in.

### Run the standalone SQL files

For a manual lab setup, create an empty PostgreSQL database and apply the schema and sample listings in order. From the host, connect through the published port (5433); the Compose-only URL using hostname `db` is for containers:

```sh
psql 'postgresql://homematch:homematch_dev@localhost:5433/homematch' -f sql/01_schema_ddl.sql
psql 'postgresql://homematch:homematch_dev@localhost:5433/homematch' -f sql/02_data_seed.sql
```

Replace the sample host connection values when `.env` uses custom credentials. Use either the standalone DDL or Alembic migrations to initialize a database, not both. After starting Compose (which initializes with Alembic), add sample data with `docker compose exec -T db sh -c 'psql -U "$POSTGRES_USER" -d "$POSTGRES_DB"' < sql/02_data_seed.sql`. Fixed IDs and `ON CONFLICT DO NOTHING` make seed reruns safe. The seed provides 52 listings across İstanbul, Ankara, İzmir, and Bursa, plus users and subtype preferences. Seed users are browse-data owners with disabled placeholder password hashes; create an account through the UI to demonstrate authenticated CRUD.

### Publish through Cloudflare Tunnel

Create a remotely managed tunnel in the Cloudflare dashboard and copy its **tunnel token** into `CLOUDFLARE_TUNNEL_TOKEN` in `.env`. A tunnel ID alone cannot authenticate a `cloudflared` connector; Cloudflare requires the tunnel token (or a credentials JSON file for locally managed tunnels). Add a Published application route for `homematch.sadecekedi.com.tr` with service `http://web:80`, then start the tunnel profile:

```sh
docker compose --profile cloudflare up -d --build
```

Cloudflare terminates HTTPS and forwards traffic through the tunnel to Nginx, which proxies API calls and uploaded images to FastAPI. Image links use the same-origin `/uploads/` path, so they work locally and through the custom domain. The `cloudflared` connector makes an outbound connection; no public host port is needed for it. Keep the tunnel token private and out of Git.

Use only development credentials locally. Set unique `POSTGRES_PASSWORD` and `JWT_SECRET` before deployment. `.env` is ignored by Git; keep real secrets out of `.env.example` and source control.

## Product flow

- **Ev arıyorum:** A member shares an introduction, preferred location, maximum monthly share, move-in date, and personal lifestyle details.
- **Ev arkadaşı arıyorum:** A member with a room available shares home details, the monthly amount requested from the incoming person, availability, and household rules.
- Members can create either or both post types. A monthly amount is displayed as entered; the app does not split rent or transfer money.
- Public visitors can browse listing cards and details. Profile introductions and lifestyle details, favorites, matching, and messaging require login.
- Matching compares only complementary post types. Its score weights location (30%), rent (30%), lifestyle (25%), and move-in date (15%). A breakdown is included with each result.
- Photos are limited to five JPEG, PNG, or WebP images per post, up to 10 MB per image. Local Compose stores image files in a persistent Docker volume; image keys are stored in PostgreSQL and files are served at `/uploads/`.

## API overview

All request and response payloads are JSON except photo uploads (`multipart/form-data`). Authentication uses a bearer token returned by register/login.

| Method | Path | Access | Purpose |
| --- | --- | --- | --- |
| `GET` | `/health` | Public | Process health |
| `GET` | `/health/ready` | Public | API and PostgreSQL readiness |
| `GET` | `/analytics/dashboard` | Public | Live KPIs and city/type summaries from PostgreSQL views |
| `POST` | `/translate` | Public | Translate up to 450 characters between Turkish and English via MyMemory |
| `POST` | `/auth/register` | Public | Create an account and return token |
| `POST` | `/auth/login` | Public | Sign in and return token |
| `GET`, `PATCH` | `/auth/me` | Member | Read/update introduction |
| `PATCH` | `/auth/me/password` | Member | Change password after verifying the current password; new password is stored as a hash |
| `GET` | `/posts` | Public | Browse/filter active posts |
| `POST` | `/posts` | Member | Create either post type |
| `GET` | `/posts/{id}` | Public | Read listing details without personal profile |
| `GET` | `/posts/{id}/profile` | Member | Read post and author's introduction/lifestyle details |
| `PATCH`, `DELETE` | `/posts/{id}` | Post author | Update or delete a post |
| `POST`, `DELETE` | `/posts/{id}/images` | Post author | Add/remove listing photos |
| `GET` | `/posts/{id}/matches` | Post author | Find and score complementary posts |
| `GET` | `/me/posts`, `/me/favorites` | Member | Read own posts and favorites |
| `PUT`, `DELETE` | `/me/favorites/{post_id}` | Member | Add/remove a favorite |
| `POST` | `/posts/{id}/conversations` | Member | Start/reuse a conversation with the post author |
| `GET` | `/me/conversations` | Member | List conversations |
| `GET`, `POST` | `/conversations/{id}/messages` | Participants | Read/send messages |

PostgreSQL integrity errors are translated to HTTP 409 responses: SQLSTATE `23505` reports a duplicate/unique conflict, and `23503` reports a foreign-key relationship conflict. The unique case can be demonstrated with duplicate registration; foreign-key constraints also protect writes that race with a concurrent delete.

Post type values are `looking_for_room` and `looking_for_roommate`. Registration requires email, password (10+ characters), display name, and a 20–1200 character introduction. Post creation validates the fields required for its selected type. The generated OpenAPI document is the detailed contract for field types and error responses.

## Project layout

```text
.
├── frontend/             # Static responsive client and Nginx API proxy
├── sql/                  # Standalone PostgreSQL DDL and demo seed listings
│   ├── 01_schema_ddl.sql
│   ├── 02_data_seed.sql
│   ├── 03_business_queries.sql
│   └── 04_concurrency_demo.sql
├── models/               # SQLAlchemy entities
├── migrations/           # Alembic schema migrations
├── routers/              # Auth, posts, profile, health, and messaging routes
├── schemas/              # Pydantic JSON request/response contracts
├── services/             # Matching and local upload storage helpers
├── database.py           # SQLAlchemy engine and session dependency
├── docker-compose.yml    # Web, API, and PostgreSQL services
└── main.py               # FastAPI app and route registration
```

The extracted course criteria are in [Lab3_Specification.md](Lab3_Specification.md). The complete rubric traceability, typed ERD, 3NF proofs, business rules, privacy/numbering assessment, differentiation, evolution log, audit, role reflection drafts, and defense checklist are in [LAB3_FINAL_DOSSIER.md](LAB3_FINAL_DOSSIER.md). The compact AI pros/cons review is in [SQL_FINAL_AUDIT.md](SQL_FINAL_AUDIT.md).

The first migration runs automatically in Compose. When changing database models, create and review a new Alembic migration before shipping the change. This is an MVP foundation; it does not include moderation, payment collection, rent transfers, or real-time messaging.
