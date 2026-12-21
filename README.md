# CampusFound

**CampusFound** is a small campus lost-and-found board. Students and staff can
see lost and found reports, search them by keyword, category, type, and status,
post items, submit claims, and review claim requests. The repository contains
the Task 5 project setup, the Task 6 database structure and route contract,
and the Task 7 client experience for the final project.

For the short project brief, see [`PROJECT_BRIEF.md`](PROJECT_BRIEF.md)
([one-page PDF](docs/CampusFound_Project_Brief.pdf)).

Task 6 references: [route contract](docs/route-contract.md),
[data model](docs/data-model.md), [ER diagram](docs/er-diagram.png), and
[full test run](docs/test-run.txt).

Task 7 references: [implemented screens and screenshots](docs/task7-screens.md)
and [manual walkthrough](docs/task7-walkthrough.md).

Task 8 references: [video walkthrough (9:48, English)](https://youtu.be/XJbxsSy9cKI),
[submission checklist](docs/task8-submission.md), and
[video script and storyboard](docs/task8-video-script.md).

![CampusFound home page](docs/screenshots/home.png)

## Video walkthrough

The 9-minute 48-second English walkthrough is at https://youtu.be/XJbxsSy9cKI. In order it
covers the problem and target users; the data model and ER diagram; one
request flow from the browser to SQLite; server contract decisions; key
frontend decisions; a live demonstration with a client-side validation error,
item creation, and inline claim approval; the test suite; and next
improvements. The application footage is recorded from the running Rails app.
The narration and timings are in
[docs/task8-video-script.md](docs/task8-video-script.md).

## What is in this repository

- A single **Rails 8.1** application using **Rails + Turbo (Hotwire)**.
- **SQLite** database with `User`, `Item`, and `Claim` models, explicit
  `ON DELETE CASCADE` foreign keys, check constraints, unique indexes,
  validations, fixtures, model tests, and repeatable seed data.
- **Full CRUD for items and claims** with standard RESTful HTML routes,
  session login/logout, owner-or-staff authorization, pagination, filters, and
  sorting. The item and claim lists use the `items_list` / `claims_list`
  **Turbo Frames**, with a small **Stimulus** controller to auto-submit
  filter selects.
- Request tests covering every route, including success, validation failure,
  not-found, and unauthorized access cases.
- **Task 7 client UX:** field-level inline errors, HTML5 + Stimulus
  client-side validation, disabled submit buttons with Saving… feedback,
  success flash messages, inline Turbo Stream claim review, visible loading
  states, a readable request-error panel with Retry, focus restoration after
  list-frame updates, skip link and visible focus styles.
- Headless Chrome system tests covering the main user flows, with an
  automated browser-console check for normal flows.
- `GET /up` health endpoint, `.env.example`, locked dependencies, RuboCop,
  Brakeman, bundler-audit, npm audit, and `bin/ci`.

Task 5 covered topic selection and project setup. Task 6 adds authentication,
the full server-side CRUD contract, request tests, and the database/route
documentation. Task 7 adds the finished client interactions on that contract:
inline validation and submission feedback, loading/empty/error states, inline
claim review, accessible focus handling, system tests, and the screen/walkthrough
records. Task 8 finalizes the delivery with the English video walkthrough,
submission record, and final verification after cleanup.

## Prerequisites

Tested with:

- **Ruby 4.0.10** (Bundler 4.0.20 comes with it). Use a recent patched Ruby;
  Brakeman flags Ruby 4.0.5 for a known critical RCE (CVE-2026-132825).
- **Node.js 26.15.0** and **npm 11.21.3** (required for esbuild/Turbo assets).
- **Chrome** (for the Task 7 system tests). Selenium Manager locates Chrome
  and downloads the matching ChromeDriver automatically if needed.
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
re-seeded with `ruby bin/rails db:seed` without duplicates. Seeds also set the
demo passwords for the three seeded accounts.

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
- `GET /login` — demo login page (accounts below)
- `GET /items` / `GET /claims` — item and claim lists (claims require login)
- `GET /up` — health check (returns HTTP 200)

Demo accounts (local development only, seeded by `db:seed`):

| Role | Email | Password |
|---|---|---|
| Student | `maya@example.edu` | `password123` |
| Student | `liam@example.edu` | `password123` |
| Staff | `lost-found@example.edu` | `password123` |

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

## Task 7 client experience

The client is the server-rendered Rails + Turbo application in this same
repository. “Running the client against the server” is therefore the Run
sequence above: start the Rails server and esbuild watcher together (`bin/dev`,
or the two PowerShell terminals), then open `http://localhost:3000`. Use the
demo accounts above to sign in. No separate SPA server or API process exists.

- **Lists:** `items_list` / `claims_list` Frames contain the filter form, results
  and pagination. Loading text is announced while Turbo marks the frame busy;
  focus returns to the edited filter (or the results heading after Clear
  filters) once the frame renders. Empty results have a dedicated message.
- **Forms:** item, claim and login forms validate required fields and limits in
  the browser with field-level messages, then submit through Turbo. Server
  422 responses re-render the form with each error next to its input, linked
  with `aria-invalid` / `aria-describedby`. Submit buttons are disabled during
  the request and show `Saving…` / `Signing in…`; successful requests show a
  server-rendered notice.
- **Inline claim review:** on an item detail page, the item owner or staff can
  Approve/Reject a pending claim; the claim row and flash notice update via a
  Turbo Stream without a full page reload. Normal claim edit screens keep the
  `302` redirect / `422` form contract.
- **Confirmation and errors:** delete/withdraw actions ask for confirmation.
  If a request cannot reach the server (or a frame cannot be rendered), a
  readable error panel appears with a **Retry** action that resubmits the
  failed form or reloads the failed frame. The normal-flow system test checks
  the browser console for errors and warnings.
- Run the browser acceptance suite with `ruby bin/rails test:system`. See
  [screens](docs/task7-screens.md) and [walkthrough](docs/task7-walkthrough.md).

## Route reference (Task 6)

Track B: server-rendered HTML with Turbo Frames. All parameter names are
`snake_case`. Full details, the authorization matrix, and field-level rules
are in [`docs/route-contract.md`](docs/route-contract.md).

### Authentication

| Route | Example request | Expected response |
|---|---|---|
| `GET /login` | `GET /login` | `200` login form; signed-in users are redirected `302` to `/` |
| `POST /login` | `POST /login` with `email=maya@example.edu&password=password123` | `302` to `/` (or the stored return path); invalid credentials `422` with alert |
| `DELETE /logout` | `DELETE /logout` | `302` to `/`; session reset |

### Items

| Route | Example request | Expected response |
|---|---|---|
| `GET /` | `GET /` | `200`; items index |
| `GET /items` | `GET /items?q=umbrella&kind=lost&status=open&category=Accessories&sort=oldest&page=1&per_page=10` | `200`; `items_list` frame; filtered, sorted, paginated list |
| `GET /items/:id` | `GET /items/1` | `200` item page; `404` if missing |
| `GET /items/new` | `GET /items/new` | `200` form; guest `302` to `/login` |
| `POST /items` | `POST /items` with `item[title]=Lost headphones&item[description]=Black case&item[kind]=lost&item[category]=Electronics&item[location]=Main Library&item[occurred_on]=2026-12-20` | `302` to `/items/:id`; invalid `422` form with errors and retained input; guest `302` to `/login` |
| `GET /items/:id/edit` | `GET /items/1/edit` | `200` form; `302` login, `404` missing, `403` non-owner student |
| `PATCH /items/:id` | `PATCH /items/1` with `item[title]=Updated&item[status]=resolved` | `302` to `/items/1`; `422` invalid; `302` login, `404`, `403` |
| `DELETE /items/:id` | `DELETE /items/1` | `302` to `/items`; `302` login, `404`, `403` |

### Claims

| Route | Example request | Expected response |
|---|---|---|
| `GET /claims` | `GET /claims?status=pending&item_id=1&sort=newest&page=1&per_page=10` | `200`; `claims_list` frame; guest `302` to `/login` |
| `GET /claims/:id` | `GET /claims/1` | `200` claim page; `404`; guest `302` to `/login` |
| `GET /claims/new` | `GET /claims/new?item_id=1` | `200` form; guest `302` to `/login` |
| `POST /claims` | `POST /claims` with `claim[item_id]=1&claim[message]=I saw it at the library` | `302` to `/claims/:id`; `422` form with errors; guest `302` to `/login` |
| `GET /claims/:id/edit` | `GET /claims/1/edit` | `200` form for claimant, item owner, or staff; `403` others; `404`; guest `302` login |
| `PATCH /claims/:id` | `PATCH /claims/1` with `claim[message]=Updated message` (claimant) or `claim[status]=approved` (owner/staff); claim-row actions also send `stream=claim_row` | `302` to `/claims/:id`; with `stream=claim_row` and Turbo Stream Accept: `200` replaces `claim_#{id}` and updates `#flash`; `422` on validation or no permitted fields; `403`; `404`; guest `302` login |
| `DELETE /claims/:id` | `DELETE /claims/1` | `302` to `/claims` for claimant/staff; `403` item owner/others; `404`; guest `302` login |

Additional rules:

- List parameters: `page` (default `1`), `per_page` (default `10`, max `50`),
  `sort` (`newest` default, `oldest`). Items also accept `q`, `kind`,
  `status`, `category`; claims accept `status` and `item_id`.
- `items_list` and `claims_list` are the only list Turbo Frames. Filter/sort
  forms target those frames; pagination links remain inside the frame. The
  Task 7 addition is one Turbo Stream response for inline claim review
  (`stream=claim_row`, replacing `claim_#{id}` and updating `#flash`); other
  successful mutations keep the `302` redirect contract.
- Validation failures re-render the form with `422`, visible field errors
  both in `.form-errors` and next to the offending input, and the entered
  values retained. `404` covers missing records; `403` covers authenticated
  users without permission.
- `user_id` and `claimant_id` are assigned from the signed-in session and
  cannot be set through request parameters. Item `status` is forced to
  `open` on create. A claimant can only edit their message; the item owner or
  staff can update claim status; the item owner cannot claim their own item.

## Test and checks

```powershell
ruby bin/rails test
ruby bin/rails test:system
ruby bin/rubocop
ruby bin/bundler-audit
ruby bin/brakeman --quiet --no-pager --exit-on-warn --exit-on-error
ruby bin/ci
```

`ruby bin/rails test` runs the model and request tests, and through
jsbundling-rails also runs the JavaScript install/build step. Run
`ruby bin/rails db:setup` first (or `ruby bin/rails db:test:prepare` if the test
database does not exist or was left in a stale state). The latest full output
is saved in [`docs/test-run.txt`](docs/test-run.txt).

`ruby bin/rails test:system` runs the Capybara + Selenium headless-Chrome main
flow tests. Chrome and a working ChromeDriver are required; the suite includes
its own browser-console check for normal flows. `ruby bin/ci` runs the complete
local CI: setup, Ruby style, gem and npm vulnerability audits, Brakeman, Rails
tests, seed replanting in the test environment, and system tests. The audit
steps need network access.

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
  `lower(trim(email))`), `role` (`student` or `staff`), `password_digest`,
  timestamps.
- **items**: `id`, `user_id` (FK → `users.id`, `ON DELETE CASCADE`), `title`,
  `description`, `kind` (`lost` or `found`), `category`, `location`,
  `occurred_on`, `status` (`open`, `claimed`, or `resolved`), timestamps.
- **claims**: `id`, `item_id` (FK → `items.id`, `ON DELETE CASCADE`),
  `claimant_id` (FK → `users.id`, `ON DELETE CASCADE`), `message`, `status`
  (`pending`, `approved`, or `rejected`), timestamps. A claimant can have at
  most one claim per item and cannot claim their own item.

Relationships: `User 1—N Item`, `Item 1—N Claim`, `User 1—N Claim`.
Schema and constraints are in [`db/schema.rb`](db/schema.rb); the full
column/index/constraint reference is [`docs/data-model.md`](docs/data-model.md)
and the diagram is [`docs/er-diagram.png`](docs/er-diagram.png). Seed data is
in [`db/seeds.rb`](db/seeds.rb).

## Repository layout

```
app/controllers/                        # items, claims, sessions, auth helpers
app/models/{user,item,claim}.rb         # models, associations, validations
app/views/items/, app/views/claims/     # CRUD pages, list frames, forms
app/views/sessions/, app/views/shared/  # login page, header, flash, errors
app/javascript/controllers/             # Stimulus search, validation, feedback
app/assets/stylesheets/application.css  # site styles
db/migrate/                              # schema, cascade FKs, indexes, passwords
db/schema.rb, db/seeds.rb               # schema and idempotent seeds
test/models/, test/integration/         # Minitest model and request coverage
test/system/, test/application_system_test_case.rb  # headless Chrome flows
docs/                                    # ERD, data model, route contract, tests
docs/screenshots/task7/, docs/task7-*.md # Task 7 screens and walkthrough
docs/task8-video-script.md, task8-submission.md # Task 8 video and delivery record
scripts/build_er_diagram.py             # ERD source/PNG generator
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

## Task 6 checklist

- [x] Migrations committed and `db/schema.rb` current; tables have primary
  keys, timestamps, explicit types, and `NOT NULL` where applicable.
- [x] Explicit `ON DELETE CASCADE` on all foreign keys; uniqueness enforced by
  unique indexes; foreign-key and filter/sort columns indexed.
- [x] ER diagram and per-table data model documentation in `docs/`.
- [x] Full CRUD routes for `items` and `claims`; authentication and
  ownership/staff authorization.
- [x] `items_list` / `claims_list` Turbo Frames; pagination, filters, and sort
  parameters; strong parameters; no N+1 queries in index actions.
- [x] Request tests cover success, validation failure (`422`), missing records
  (`404`), and unauthorized access (`302`/`403`).
- [x] README documents every route with an example request and expected
  response; route contract in `docs/route-contract.md`; full test output in
  `docs/test-run.txt`.

## Task 7 checklist

- [x] Rails routes for list, detail, create and edit screens; server-rendered
  pages and Frames remain the single source of displayed data.
- [x] Full CRUD for items and claims in the client, including inline claim
  review, confirmation prompts, and the dedicated create/edit pages.
- [x] List Frames with pagination/filter/sort query parameters, loading
  feedback, empty states, focus restoration, and explicit error/retry states.
- [x] Forms with HTML5 + Stimulus client validation, server-side inline field
  errors and ARIA wiring, disabled submit buttons during requests, and success
  notices.
- [x] Detail views show related records; responsive layout, semantic markup,
  labelled controls, skip link, and visible focus styles.
- [x] Automated headless-Chrome system tests for the main flows and a
  normal-flow browser-console check; clean-clone steps recorded in
  `docs/verification.md`.
- [x] README client run instructions, implemented-screen list with
  screenshots, and manual walkthrough record for Teams delivery.

## Task 8 checklist

- [x] Final application state on `main`, with unused framework scaffolding,
  commented-out configuration, and temporary files removed.
- [x] README has setup, run, test, project brief, ER diagram, data model and
  route reference; Task 8 video section points to the walkthrough.
- [x] 5–10 minute English walkthrough with voice and running-app footage,
  covering the required topics in order plus a validation error.
- [x] Server tests and headless-Chrome system tests re-run after cleanup and
  recorded in `docs/test-run.txt` and `docs/task7-system-test-run.txt`.
- [x] Video script, timeline and submission record in `docs/task8-video-script.md`
  and `docs/task8-submission.md`.
- [x] Fresh-clone setup and test run recorded below (see [Verification](#verification)).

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
