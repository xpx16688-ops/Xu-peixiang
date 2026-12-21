# Verification Record

Environment: Windows 11, Ruby 4.0.10 (Bundler 4.0.20), Rails 8.1.4.1,
Node.js 26.15.0, npm 11.21.3, SQLite. Task 6 adds bcrypt 3.1.22 and
Kaminari 1.3.3. Task 7 adds Capybara 3.40, Selenium 4.55, and Chrome 158
(headless) for the system suite. Task 6 counts below are historical; current
Task 7 counts are in the next section.

## Task 6 local verification (completed)

| Check | Command | Result |
|---|---|---|
| Dependency check | `bundle check` | satisfied |
| JavaScript build | `npm run build` | exit 0 |
| Migrations from scratch | `ruby bin/rails db:migrate` (8 migrations) | exit 0; `db/schema.rb` matches the committed schema (version `2026_12_20_133200`) |
| Populated-database FK migration | seed → `db:rollback STEP=2` → `db:migrate` | users/items/claims stayed 3/4/4 in both directions; `PRAGMA foreign_key_check` empty; schema diff empty |
| Seed data | `ruby bin/rails db:seed` (twice) | exit 0 both times; 3 users, 4 items, 4 claims |
| Test-environment seeds | `RAILS_ENV=test ruby bin/rails db:seed:replant` | exit 0; 3 users, 4 items, 4 claims |
| Automated tests | `ruby bin/rails test` | 83 runs, 441 assertions, 0 failures, 0 errors, 0 skips |
| Request coverage | model + request tests | items and claims: index/show/new/create/edit/update/destroy; auth; 403; 404; 422 errors and retained input; frames; filters/sort/pagination; N+1 query checks |
| Ruby style | `ruby bin/rubocop` | 44 files inspected, no offenses |
| Gem audit | `ruby bin/bundler-audit` | no vulnerabilities found |
| npm audit | `npm audit --audit-level=high` | passed |
| Brakeman | `ruby bin/brakeman --quiet --no-pager --exit-on-warn --exit-on-error` | 0 warnings, 0 errors |
| Local CI | `ruby bin/ci` | passed; all seven steps (46.46s) |
| HTTP smoke checks | `/up`, `/`, `/items`, `/items/new`, `/items/:id`, `/items/:id/edit`, `/claims`, `/claims/new`, `/claims/:id`, `/claims/:id/edit` | `/up` and all signed-in pages returned 200 in a manual session; guests requesting mutations/claims returned 302 to `/login` |
| Full test output | [`test-run.txt`](test-run.txt) | captured |

Task 6 database notes:

- All three foreign keys now have explicit `ON DELETE CASCADE`;
  `items.user_id`, `claims.item_id`, `claims.claimant_id`.
- The FK migration runs with `disable_ddl_transaction!`, disables referential
  integrity around its explicit transaction, and calls
  `check_all_foreign_keys_valid!` before re-enabling checks. This preserves
  existing claims on populated SQLite databases.
- Additive indexes for filter/sort columns: `items.status`,
  `items(created_at, id)`, `claims.status`, `claims(created_at, id)`.
- Password migration backfills existing users with a random bcrypt digest
  before enforcing `NOT NULL`; seeds set the three demo passwords.

## Clean-clone verification (Task 6, completed)

Performed from a fresh `git clone` of the Task 6 code/tests commit `58b0c84`
into a temporary directory. The clone contained no `.env`,
`config/master.key`, `node_modules`, SQLite database, or built JavaScript.
Subsequent changes after `58b0c84` are documentation/verification updates only.

| Step | Command | Result |
|---|---|---|
| Install Ruby dependencies | `bundle install` | exit 0 |
| Install JavaScript dependencies | `npm ci` | exit 0 |
| Create and seed database | `ruby bin/rails db:setup` | exit 0; created `storage/development.sqlite3` and `storage/test.sqlite3`; seeded 3 users, 4 items, 4 claims |
| Run tests | `ruby bin/rails test` | 83 runs, 441 assertions, 0 failures, 0 errors, 0 skips |
| Full local CI | `ruby bin/ci` | passed in 43.51s (all seven steps) |
| Start web + JS processes | Git Bash `bin/dev` with `PORT=3114` | `web.1` (Puma) and `js.1` (esbuild watch) both started; esbuild reported its build finished |
| Health check | `GET /up` | 200 |
| Home page | `GET /` | 200; 4 item cards; `items_list` frame; seeded item visible |
| Filters/pagination | `GET /items?kind=found&status=open&sort=oldest&page=1&per_page=10` | 200; 1 matching card |
| Frame markup | `GET /items?q=umbrella` | 200; form inside `items_list`; card link has `data-turbo-frame="_top"` |
| Auth smoke | guest `GET /claims`, `GET /items/new`; login `maya@example.edu` then item/claim pages | guest requests 302 to `/login`; signed-in pages 200 |
| Assets | CSS and JS URLs linked from `/` | both 200 |

The clone's working tree stayed clean after the run; only ignored runtime files
(database, logs, built assets) were created.

## Task 8 clean-clone verification (completed)

Performed on 2026-12-21 from a fresh `git clone` of Task 8 commit `952e0b1`
(documentation, scaffolding cleanup, Task 8 submission record and video script)
into a temporary directory. The clone contained no `.env`, `config/master.key`,
`node_modules`, SQLite database, or built JavaScript.

| Step | Command | Result |
|---|---|---|
| Install Ruby dependencies | `bundle install` | exit 0 |
| Install JavaScript dependencies | `npm ci` | exit 0 |
| Create and seed database | `copy .env.example .env`; `ruby bin/rails db:setup` | created development/test SQLite databases; seeded 3 users, 4 items, 4 claims |
| Model/request tests | `ruby bin/rails test` | 87 runs, 483 assertions, 0 failures, 0 errors, 0 skips |
| System tests | `ruby bin/rails test:system` | 15 runs, 100 assertions, 0 failures, 0 errors, 0 skips |

The local Task 8 CI run on the same commit also passed RuboCop, Brakeman,
bundler-audit, npm audit, seeds replant and system tests; full output is in
`docs/task8-ci-run.txt`.

## Task 7 local verification (completed)

| Check | Command | Result |
|---|---|---|
| Model/request tests | `ruby bin/rails test` | 87 runs, 483 assertions, 0 failures, 0 errors, 0 skips |
| System tests | `ruby bin/rails test:system` | 15 runs, 100 assertions, 0 failures, 0 errors, 0 skips |
| Ruby style | `ruby bin/rubocop` | 46 files inspected, no offenses |
| Security/local CI | `ruby bin/ci` | passed all 8 steps, including Ruby tests, seed replant, and system tests (1m28.36s) |
| System-test details | headless Chrome flows | filter/clear/sort, pagination, client + server validation, item create/edit/delete with confirmation, claim create/edit/withdraw, inline claim approval, submit-disabled state, loading state, network-error + Retry (frames, full-page forms, full-page links), 5xx recovery for forms and links, duplicate-claim inline error, focus after pagination/retry/approve, normal-flow console check |
| Live browser audit | Chrome 158 headless against seeded dev server | 8 screenshots captured in `docs/screenshots/task7/`; no normal-flow SEVERE/WARNING console entries |
| Responsive check | items index, item detail, item form, claims index, claim detail at 1440 / 768 / 390 widths | 15/15 combinations had `scrollWidth <= innerWidth`; no horizontal overflow; mobile viewport measured at 390×844 |
| Manual walkthrough | [`task7-walkthrough.md`](task7-walkthrough.md) | all user-story rows recorded |
| Test outputs | [`test-run.txt`](test-run.txt), [`task7-system-test-run.txt`](task7-system-test-run.txt) | captured |

Task 7 interaction notes:

- `test/application_system_test_case.rb` registers a Chrome 158 headless driver
  with browser logging enabled. Capybara 3.40's storage reset calls
  `Storage.clearDataForOrigin` with origin `*`, which Chrome 158 rejects; the
  test helper prepends a small reset workaround that clears cookies through the
  normal Selenium storage path and navigates to `about:blank`.
- The console check is deliberately limited to normal flows. Chrome's browser
  log reports the expected `422` network response and the deliberately
  simulated network rejection as console entries; those error flows have
  dedicated system tests asserting the inline errors, error panel, and Retry
  recovery.
- Forms use server-side inline errors plus a Stimulus client validation
  layer; submit buttons are disabled during Turbo requests and restored on
  completion. `app_feedback_controller.js` handles Retry/focus/error UI using
  Turbo events only; it does not issue ad-hoc fetch requests. The only fetch
  override is in system tests to simulate a network failure.
- `config/ci.rb` runs the system test step after Rails tests and seed replant.
- `app_feedback_controller.js` intercepts `turbo:before-fetch-response` for
  HTTP 5xx responses so a full-page form/link or frame keeps its current DOM
  and shows the Retry panel. Forms, frame links and anchors all have retry
  paths; frame retries restore focus to the results heading. Claim-row Turbo
  Stream replacements focus the new status text.
- The claim Item select aggregates server errors recorded on `:item`,
  `:item_id`, and `:claimant_id`, so missing-item, duplicate-claim and
  self-claim failures render next to the control.
- The system tests use browser JavaScript for the claim-message value and one
  click helper where Capybara's synthetic key/pointer input was flaky on
  Chrome 158 headless after Turbo page transitions; the real form submission,
  Turbo Stream handling, redirects, database writes and console logs are still
  exercised through the browser. Live manual checks also typed and clicked in
  the same flows normally.

## Task 7 clean-clone verification (completed)

Performed from a fresh `git clone` of final Task 7 HEAD `e1d5f99` (code/tests
commit `af93ca0`; later commits are documentation-only) into a temporary
directory. The clone contained no `.env`, `config/master.key`, `node_modules`,
SQLite database, or built JavaScript.

| Step | Command | Result |
|---|---|---|
| Install Ruby dependencies | `bundle install` | exit 0 |
| Install JavaScript dependencies | `npm ci` | exit 0 |
| Create and seed database | `ruby bin/rails db:setup` | exit 0; created development/test SQLite databases; seeded 3 users, 4 items, 4 claims |
| Model/request tests | `ruby bin/rails test` | 87 runs, 483 assertions, 0 failures, 0 errors, 0 skips |
| System tests | `ruby bin/rails test:system` | 15 runs, 100 assertions, 0 failures, 0 errors, 0 skips |
| Full local CI | `ruby bin/ci` | passed in 1m27.94s, including system tests |
| Start web + JS processes | Git Bash `bin/dev` with `PORT=3116` | `web.1` (Puma) and `js.1` (esbuild watch) both started; esbuild reported its build finished |
| Health/home | `GET /up`, `GET /` | 200; 4 seeded item cards; `items_list` frame; `Post an item` CTA present |
| Auth smoke | `GET /login` then POST as `maya@example.edu` | login page 200; signed-in home 200 with Maya Chen visible |
| Client pages | `/items/1`, `/items/new`, `/claims`, `/claims/1` | all 200 in the signed-in session |
| Assets | CSS and JS URLs linked from `/` | both 200 |

The clone's working tree stayed clean after the run; only ignored runtime files
(database, logs, built assets) were created.
