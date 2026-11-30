# Database Systems I — Lab 3 Final Project Specification

**Department:** Computer Engineering  
**Course:** Database Systems I, Fall 2026  
**Instructor:** Prof. Mohammed Mohammed KHALIL  
**Lab Supervisor:** Res. Asst. Seyda YONCACI  
**Final live defense:** December 14, 2026  
**Grading:** Lab 1 (25%) + Lab 2 (25%) + Lab 3 Final (50%) = 100% of course grade  
**Submission:** One PDF named `Squad_XX_FinalReport.pdf` plus GitHub repository

> **Cardinal evaluation principle:** 100% joint responsibility and spontaneous individual defense. Instructors may ask any member about any system part (for example, the BO may write SQL joins or the CED may explain 3NF or locking). “That was my teammate's part” incurs an immediate 10–15 point penalty for that student.

## Frontend and AI guidance

A clean, simple, functional interface is sufficient. Priority is live database connectivity, real CRUD, and catching MySQL errors 1062 (unique) and 1451 (FK). AI tools are unrestricted for generating boilerplate and templates; students must understand the connection to the live database.

## 1. Competitive differentiation, problem-solution fit, and schema evolution

- Contrast the platform against legacy tools. Explain the operational bottlenecks, compliance risks, and financial mismatches the relational schema addresses.
- Keep a transparent schema evolution changelog documenting every design flaw corrected since Labs 1 and 2, such as missing entities, orphan FKs, calculated columns moved to dynamic views per Steve Conger rules, and junction-table expansions.

## 2. Deliverables by engineering pillar

### Business Owner (BO) — traceability and differentiation

- Differentiation report: comparative analysis demonstrating operational ROI and problem-solution fit.
- Traceability matrix mapping business rules `BR-01..10+` to exact tables, columns, constraints, or triggers.
- Legal/privacy compliance: KVKK/GDPR PII masking (TCKN/cards) and gapless sequential document numbering.

### Database Designer (DD) — DDL, normalization, integrity

- Polished physical Crow's Foot ERD matching 100% of the live database, including SQL data types.
- Mathematical 1NF → 2NF → 3NF/BCNF proofs for at least three core tables.
- Executable master DDL `01_schema_ddl.sql` with UTF-8, constraints, and cascade rules.
- Steve Conger views: dynamically compute totals, taxes, or overdue penalties without storing static calculated columns.

### AI Developer (AID) — analytics, audit, reflections

- High-volume seed data `02_data_seed.sql`: 50–100+ coherent, statistically valid rows across core entities.
- At least five advanced analytics queries in `03_business_queries.sql`: joins, aggregates, window functions, and CTEs.
- Concurrency/race control: working `SELECT ... FOR UPDATE` in InnoDB transactions.
- AI Final System Audit: ingest the complete final schema/DDL into an LLM and report architectural strengths and weaknesses/bottlenecks.
- Four individual member reflections: one paragraph each evaluating AI feedback from the member's role lens (BO/business logic, DD/schema, AID/analytics, CED/UX).

### Client & Endpoint Developer (CED) — application and CRUD

- Live interactive application (Streamlit, Flask/FastAPI, React, .NET) connected to live MySQL.
- Complete UI Create, Read, Update, Delete/Archive lifecycle.
- Catch MySQL errors 1062 (Unique) and 1451/1452 (FK integrity), with clear alerts.
- Live analytics dashboard with real-time charts and KPIs querying database views dynamically.

## 3. Evaluation rubric (100 points; 50% of overall course grade)

| Dimension | Lead role | Points | Success criteria |
|---|---|---:|---|
| Competitive Differentiation & Evolution Log | BO / All | 10 | Problem-solution fit vs. existing tools; transparent changelog of corrected ERD flaws. |
| Physical ERD & Schema Normalization | DD | 15 | Crow's Foot ERD; SQL data types; 1NF–2NF–3NF proofs for 3 tables; Conger views. |
| Executable MySQL Scripts (01 & 02) | DD / AID | 15 | MySQL Workbench syntax; strict constraints; 50–100+ coherent seed rows. |
| Advanced SQL Queries & Concurrency (03) | AID | 10 | Five complex queries (joins, windows, CTEs); working `FOR UPDATE` transaction preventing races. |
| AI Final System Audit & 4 Member Reflections | AID / All | 10 | Full DDL audit via LLM; four role-specific critiques of AI feedback. |
| Interactive Working Application & CRUD | CED | 15 | Live MySQL UI, CRUD, and database exception handling. |
| Traceability Matrix & Legal Compliance | BO | 10 | BR-01..10+ mapped to constraints/triggers; KVKK masking; gapless legal numbering audit. |
| Live Defense & Individual Oral Q&A | All (individual) | 15 | Each member can explain any schema or code section. |
| **Total** | — | **100** | — |

## 4. Immediate deductions and disqualification triggers

| Violation | Deduction |
|---|---:|
| Cannot answer because a section belonged to a teammate | −10 to −15 per student |
| Broken `01_schema_ddl.sql` syntax or FK creation in MySQL Workbench | −15 |
| Fake/disconnected UI using mock JSON or in-memory data instead of live MySQL | −20 |
| Missing GitHub repository or nonfunctional README setup | −10 |
| Unresolved M:N relationship without explicit junction table | −10 |

## 5. Presentation protocol — December 14, 2026

- Submission deadline: Monday, December 14, 2026, 09:00 AM via Google Classroom.
- Submit one `Squad_XX_FinalReport.pdf` with the active GitHub repository link on page 1.
- Ten-minute presentation: five-minute system walkthrough (differentiation, ERD evolution, key SQL, live CRUD), followed by five minutes of spontaneous individual questions.
- Bring the squad laptop with MySQL Workbench and the application ready.
