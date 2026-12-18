# CampusFound — Project Brief

**Course task:** Task 5 — Topic Selection and Project Setup

## Topic

**CampusFound — a campus lost-and-found board.**

Campus lost-and-found messages are normally scattered across chat groups,
noticeboards, and social posts. They go out of date, get duplicated, and rarely
record whether an item was claimed or returned. CampusFound gives the campus
one place to publish lost/found reports, search for matching items, and track
claims from submission to resolution.

## Target users

- **Students and faculty/staff** who have lost an item or found someone else's.
- **Campus lost-and-found desk staff** who register found items and help
  verify claims.

## Core user stories

1. **As a student, I want to post a lost or found item with a title, category,
   location, date, and description, so that the campus community can identify
   and recover it.**
2. **As a student, I want to search and filter open posts by keyword, type,
   category, location, and status, so that I can quickly find a matching
   item.**
3. **As a post owner or campus staff member, I want to review claim requests
   and mark an item as resolved, so that ownership is confirmed and stale
   posts are closed.**

## Main entities and relationships

| Entity | Key fields | Relationships |
|---|---|---|
| **User** | id, name, email (normalized, unique), role (`student` / `staff`) | has many Items; has many Claims as claimant |
| **Item** | id, user_id, title, description, kind (`lost` / `found`), category, location, occurred_on, status (`open` / `claimed` / `resolved`) | belongs to a User; has many Claims |
| **Claim** | id, item_id, claimant_id, message, status (`pending` / `approved` / `rejected`) | belongs to an Item; belongs to a User as claimant |

Relationships: `User 1—N Item`, `Item 1—N Claim`, `User 1—N Claim`.

The intended complete CRUD workflow is: users create, view, edit, and delete
their own item reports; users create, view, and withdraw claims; item owners
or staff approve or reject claims (update); resolving an item marks it
`resolved`. A user may submit only one claim per item and cannot claim their
own item.

## Chosen stack and frontend approach

**Rails 8.1 + Rails + Turbo (Hotwire)** in a single Rails application, with
**SQLite** for storage, **esbuild** for JavaScript, and **Minitest** for tests.
JavaScript dependencies are locked with `package-lock.json`; Ruby dependencies
are locked with `Gemfile.lock`.

### Why Rails + Turbo

- CampusFound is a CRUD-and-form application; **Turbo Frames** handle
  in-place search/filter updates and **Turbo Streams** fit inline claim/status
  updates, with **Stimulus** for small interactions such as auto-submitting
  filters.
- A single Rails app keeps one repository, one development process for the
  back end, no separate API contract, and no CORS setup. This reduces the
  moving parts for a clean-clone setup and leaves more time for the project
  domain.
- The choice is deliberately fixed for the rest of the course, so later
  features continue to use Hotwire rather than introducing a second SPA
  stack.

## Task 5 setup status

The repository contains the single Rails app, `User`/`Item`/`Claim` models and
seeds, a Turbo Frame search/filter home page, `.env.example`, README, locked
dependencies, and automated checks. The application boots cleanly, the
database is created and seeded with `bin/rails db:setup`, and `GET /up`
returns HTTP 200. All code and content are original to this project.
