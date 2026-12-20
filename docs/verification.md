# Verification Record

Environment: Windows 11, Ruby 4.0.10 (Bundler 4.0.20), Rails 8.1.4.1,
Node.js 26.15.0, npm 11.21.3, SQLite. Task 6 adds bcrypt 3.1.22 and
Kaminari 1.3.3.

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
