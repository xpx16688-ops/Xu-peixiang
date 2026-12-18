# CampusFound

**CampusFound** is a small campus lost-and-found board. Students and staff can
see lost and found reports, search them by keyword, category, type, and status,
and follow claims for an item. This repository is the Task 5 project setup for
the final project: the topic, data model, a working Rails + Turbo application,
and the delivery tooling are in place.

For the short project brief, see [`PROJECT_BRIEF.md`](PROJECT_BRIEF.md)
([one-page PDF](docs/CampusFound_Project_Brief.pdf)).

![CampusFound home page](docs/screenshots/home.png)

## What is in this repository

- A single **Rails 8.1** application using **Rails + Turbo (Hotwire)**.
- **SQLite** database with `User`, `Item`, and `Claim` models, database-level
  constraints, validations, fixtures, model tests, and repeatable seed data.
- A home page that lists seeded items and uses a **Turbo Frame** for
  keyword/filter search, with a small **Stimulus** controller to auto-submit
  select filters.
- `GET /up` health endpoint, `.env.example`, locked dependencies, RuboCop,
  Brakeman, bundler-audit, npm audit, and `bin/ci`.

Task 5 covers topic selection and project setup. Full CRUD screens, sign-in,
and the claim approval workflow are planned for the later course tasks; the
data model is already shaped for that workflow.

## Prerequisites

Tested with:

- **Ruby 4.0.10** (Bundler 4.0.20 comes with it). Use a recent patched Ruby;
  Brakeman flags Ruby 4.0.5 for a known critical RCE (CVE-2026-132825).
- **Node.js 26.15.0** and **npm 11.21.3** (required for esbuild/Turbo assets).
- **Git**.
- SQLite is embedded; no separate database server is needed.

First-time `bundle install` and `npm ci` need access to the RubyGems and npm
registries (or warm caches). Running `ruby bin/rails test` also triggers the
JavaScript build through jsbundling-rails, so Node/npm is required for tests
too. The security audit steps need network access.

## Setup

Commands below use `ruby bin/rails ...` so they work in PowerShell, Git Bash,
macOS, and Linux alike. Run them from the repository root.

```powershell
bundle install
npm ci
Copy-Item .env.example .env   # optional; defaults work without .env
ruby bin/rails db:setup
```

On macOS/Linux/Git Bash, the copy step is `cp .env.example .env`.

`db:setup` creates the SQLite database, loads the schema, and runs the seeds.
The seeds are idempotent: 3 users, 4 items, and 4 claims are created and can be
re-seeded with `ruby bin/rails db:seed` without duplicates.

Alternatively, `ruby bin/setup --skip-server` runs `bundle check`/`install`,
`npm ci`, and `db:prepare` in one step.

## Run

Start the Rails server and the esbuild watcher together:

```bash
bin/dev
```

This works in Git Bash, WSL, macOS, and Linux. On Windows PowerShell, `bin/dev`
needs a POSIX shell; use two terminals instead:

```powershell
# Terminal 1: rebuild JavaScript on change
npm run build -- --watch

# Terminal 2: Rails server
ruby bin/rails server
```

Then open <http://localhost:3000>. Useful endpoints:

- `GET /` — home page with the seeded items and search/filter panel
- `GET /items?q=umbrella&kind=lost&status=open&category=Accessories` —
  Turbo Frame search/filter results
- `GET /up` — health check (returns HTTP 200)

The development server uses port 3000 by default. The two run methods read
`PORT` differently:

- `bin/dev` exports `PORT` from its own shell environment (default 3000), so a
  `PORT` value that exists only in `.env` does **not** change `bin/dev`'s
  port. Set it in the shell for `bin/dev`: `PORT=4000 bin/dev`.
- `ruby bin/rails server` loads `.env` through dotenv-rails, so `PORT` in
  `.env` does change its listening port. A `PORT` set in the shell takes
  precedence in both cases.

Examples for a direct server and for `bin/dev`:

```powershell
# Powershell: direct server with a shell override
$env:PORT = 4000
ruby bin/rails server
```

```bash
PORT=4000 bin/dev
PORT=4000 ruby bin/rails server
```

`GET /up` should return 200 and `/` should show the four seeded items.

## Test and checks

```powershell
ruby bin/rails test
ruby bin/rubocop
ruby bin/bundler-audit
ruby bin/brakeman --quiet --no-pager --exit-on-warn --exit-on-error
ruby bin/ci
```

`ruby bin/rails test` runs the model and integration tests, and through
jsbundling-rails also runs the JavaScript install/build step. If a test
database was left in a stale state, run `ruby bin/rails db:test:prepare` once
first.

`ruby bin/ci` runs the complete local CI: setup, Ruby style, gem and npm
vulnerability audits, Brakeman, Rails tests, and seed replanting in the test
environment. The audit steps need network access.

## Configuration

Copy `.env.example` to `.env` and adjust values for local development. `.env`
and `config/master.key` are ignored by Git; never commit real secrets.

| Variable | Purpose | Default |
|---|---|---|
| `APP_NAME` | Page title and site name | `CampusFound` |
| `PORT` | Port for `bin/dev` (shell/default only) and `ruby bin/rails server` (`.env` or shell; shell wins) | `3000` |
| `RAILS_MAX_THREADS` | Puma threads / SQLite pool | Puma: `3`; SQLite pool: `5` |
| `DATABASE_URL` | Optional SQLite database URI override | `storage/development.sqlite3` |
| `RAILS_MASTER_KEY` | Only if `config/master.key` is not deployed | not set |

`APP_NAME`, `RAILS_MAX_THREADS`, `DATABASE_URL` (when uncommented), `PORT`
(for a direct `ruby bin/rails server`), and `RAILS_MASTER_KEY` are loaded from
`.env` by dotenv-rails in development/test; process environment variables take
precedence. `bin/dev` sets `PORT` from its own shell before starting its child
processes, so set `PORT` in the shell when using `bin/dev`. The values in
`.env.example` are safe placeholders.

## Database schema

- **users**: `id`, `name`, `email` (normalized, unique index on
  `lower(trim(email))`), `role` (`student` or `staff`), timestamps.
- **items**: `id`, `user_id` (FK), `title`, `description`, `kind`
  (`lost` or `found`), `category`, `location`, `occurred_on`, `status`
  (`open`, `claimed`, or `resolved`), timestamps.
- **claims**: `id`, `item_id` (FK), `claimant_id` (FK to users), `message`,
  `status` (`pending`, `approved`, or `rejected`), timestamps. A claimant can
  have at most one claim per item and cannot claim their own item.

Relationships: `User 1—N Item`, `Item 1—N Claim`, `User 1—N Claim`.
Schema and constraints are in [`db/schema.rb`](db/schema.rb); seed data is in
[`db/seeds.rb`](db/seeds.rb).

## Repository layout

```
app/controllers/items_controller.rb     # home + search/filter
app/models/{user,item,claim}.rb         # models, associations, validations
app/views/items/                        # index, item partial
app/javascript/controllers/             # Stimulus search form controller
app/assets/stylesheets/application.css  # site styles
db/migrate/                              # users, items, claims, hardening
db/schema.rb, db/seeds.rb               # schema and idempotent seeds
test/models/, test/integration/         # Minitest coverage
docs/                                    # UI screenshot and extra notes
PROJECT_BRIEF.md                        # one-page Task 5 brief
```

## Task 5 checklist

- [x] Chosen topic: CampusFound (campus lost-and-found), two+ related entities
  with a complete CRUD workflow planned and modelled.
- [x] Chosen frontend approach: **Rails + Turbo**, no separate SPA.
- [x] One Git repository, single Rails application.
- [x] Application starts without errors; `GET /up` returns 200.
- [x] `ruby bin/rails db:setup` creates and seeds the database.
- [x] Configuration documented in `.env.example`; no secrets committed.
- [x] README covers prerequisites, setup, run, and test commands.
- [x] Dependencies locked in `Gemfile.lock` and `package-lock.json`.
- [x] Clean-clone verification recorded below (see [Verification](#verification)).

## Verification

The final clean-clone verification is performed from a fresh Git clone using
the commands in this README. Results are committed in the verification record
under [`docs/verification.md`](docs/verification.md).

## Environment notes

- **Bootsnap removed.** Bootsnap 1.27 raised `Errno::E-01` when opening Ruby
  files under this Windows workspace path (which contains Chinese characters).
  It is optional and was removed from `Gemfile` and `config/boot.rb`.
- **`bin/dev` on Windows:** Foreman needs a POSIX shell. Use Git Bash for
  `bin/dev`, or use the two-terminal commands above. Do not call `bin/dev` from
  non-interactive scripts.
- The project uses SQLite for simple clean-clone setup. No PostgreSQL/MySQL
  service is required.
