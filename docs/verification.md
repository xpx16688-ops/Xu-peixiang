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

## Clean-clone verification (pending)

This section will record the final check performed from a fresh clone using
only the commands documented in the README. The check will cover dependency
installation, `ruby bin/rails db:setup`, the test suite, server boot, `/up`,
and the home page/search results.
