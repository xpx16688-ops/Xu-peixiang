# Verification Record

Environment: Windows 11, Ruby 4.0.10 (Bundler 4.0.20), Rails 8.1.4.1,
Node.js 26.15.0, npm 11.21.3, SQLite.

## Local verification (completed)

| Check | Command | Result |
|---|---|---|
| Dependency check | `bundle check` | satisfied |
| JavaScript build | `npm run build` | exit 0 |
| Migrations from scratch | `ruby bin/rails db:create db:migrate` | exit 0; schema matches committed `db/schema.rb` |
| Rollback and re-migrate | `ruby bin/rails db:rollback STEP=2` then `ruby bin/rails db:migrate` | exit 0; unique email index restored on rollback; schema matches afterward |
| Seed data | `ruby bin/rails db:seed` (twice) | exit 0 both times; 3 users, 4 items, 4 claims |
| Test-environment seeds | `RAILS_ENV=test ruby bin/rails db:seed:replant` | exit 0; 3 users, 4 items, 4 claims |
| Automated tests | `ruby bin/rails test` | 34 runs, 129 assertions, 0 failures, 0 errors |
| Ruby style | `ruby bin/rubocop` | 36 files inspected, no offenses |
| Gem audit | `ruby bin/bundler-audit` | no vulnerabilities found |
| npm audit | `npm audit --audit-level=high` | passed |
| Brakeman | `ruby bin/brakeman --quiet --no-pager --exit-on-warn --exit-on-error` | no warnings |
| Local CI | `ruby bin/ci` | passed (all seven steps) |
| HTTP smoke checks | `GET /up`, `GET /`, `GET /items?...` | 200; `/` shows 4 seeded items; filters return matching cards |
| `bin/dev` (Git Bash) | `bin/dev` with web + js processes | both processes start; `/up` 200 and JS/CSS assets 200 |

## Clean-clone verification (completed)

Performed from a fresh `git clone` of this repository into a temporary
directory. The clone contained no `.env`, `config/master.key`, `node_modules`,
SQLite database, or built JavaScript.

| Step | Command | Result |
|---|---|---|
| Install Ruby dependencies | `bundle install` | exit 0; 20 Gemfile dependencies, 106 gems installed |
| Install JavaScript dependencies | `npm ci` | exit 0 |
| Create and seed database | `ruby bin/rails db:setup` | exit 0; created `storage/development.sqlite3` and `storage/test.sqlite3`; seeded 3 users, 4 items, 4 claims |
| Run tests | `ruby bin/rails test` | 34 runs, 129 assertions, 0 failures, 0 errors, 0 skips |
| Full local CI | `ruby bin/ci` | passed (all seven steps) |
| Start web + JS processes | Git Bash `bin/dev` (with `PORT=3111`) | `web.1` (Puma) and `js.1` (esbuild watch) both started; esbuild watcher reported its build finished |
| Health check | `GET /up` | 200 |
| Home page | `GET /` | 200; 4 item cards; seeded item "Black foldable umbrella" visible |
| Filtered request | `GET /items?kind=found&status=open` | 200; 1 matching card |
| Assets | CSS and JS URLs linked from `/` | both 200 |

After the run, `git status` in the clone is clean; only ignored runtime files
(database, logs, built assets) were created.
