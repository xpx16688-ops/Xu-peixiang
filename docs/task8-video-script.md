# Task 8 — video walkthrough script and storyboard

**Project:** CampusFound — campus lost-and-found board  
**Presenter:** Xu Peixiang  
**Repository:** <https://github.com/xpx16688-ops/Xu-peixiang>  
**Video:** 9:48 minutes · 1600×900 · English narration recorded by Xu Peixiang
**Editorial note:** The supplied voice recordings were lightly retimed (quiet gaps trimmed, tempo and level normalised) for the final runtime. All application footage was recorded from the running Rails + Hotwire app.

## Required-order coverage

| Required topic | Scene(s) | Starts at |
|---|---|---|
| Problem and target users | problem | 0:27 |
| Data model and ER diagram | data | 1:16 |
| Request flow from client to database for one feature | flow | 2:36 |
| Server contract decisions (routes, responses, error handling) | server | 4:01 |
| Key frontend decisions | frontend | 5:31 |
| Live demonstration of main flows including a validation error | demo_login_filter, demo_item_validation, demo_item_created, demo_claim_review | 6:40 |
| Test suite | tests | 8:15 |
| What I would improve next | improvements | 9:05 |

## Scene-by-scene script

### 0:00–0:27 — Title and introduction

**Visual:** Title slide  
**Narration:** Hello, I'm Xu Peixiang, and this is my final walkthrough of CampusFound: a campus lost-and-found board built with Rails, Hotwire and SQLite. I will cover the problem, the data model, one request flow, the server and frontend decisions, a live demo, tests, and next improvements.

### 0:27–1:16 — Problem and target users

**Visual:** Problem slide with the CampusFound item directory  
**Narration:** At school, lost-and-found messages are scattered across chat groups, noticeboards and social posts. They become outdated, get duplicated, and rarely record whether an item ever found its way home. CampusFound gives the campus one shared place to post lost and found reports, search for matches, and track claims from submission to resolution. The target users are students, faculty and staff who lose or find things, plus the lost-and-found desk staff who help verify ownership. The core user stories are: post an item, find an item, and review a claim.

### 1:16–2:36 — Data model and ER diagram

**Visual:** Video-friendly ER diagram  
**Narration:** The application stores three entities. This is the same model as the ER diagram in the documentation. A User has a name, a normalized unique email, a role of student or staff, and a password digest. An Item belongs to a user and carries a title, description, kind: lost or found, category, location, date, and status: open, claimed, or resolved. A Claim belongs to one item and one claimant, and carries a message and a status: pending, approved, or rejected. All three foreign keys use ON DELETE CASCADE at the database level. The database also enforces check constraints for the roles and status values, a normalized unique email index, and a unique index on item plus claimant, so one person cannot submit two claims for the same item. A model validation also prevents an owner from claiming their own item. Indexes support the filters and sorts used by the lists, including kind, status, category, created_at and item_id. The claim count on a card is computed when needed, not stored twice.

### 2:36–4:01 — One request flow: creating an item

**Visual:** Request flow diagram  
**Narration:** Let me follow one feature from browser to database: creating an item. The user submits the form on the new item page. Because this is a server-rendered Rails and Turbo application, Turbo sends a form request to POST /items. The router reaches ItemsController#create. The controller assigns the item to the signed-in user and permits only title, description, kind, category, location, and occurred on; it ignores user_id and forces the starting status to open. The Item model validates required fields and the allowed kind and status. If everything is valid, ActiveRecord saves the row to SQLite, and the controller redirects to the item page with a success notice. If a validation fails, nothing is saved: the form is re-rendered with HTTP 422, the entered values stay in place, and field-level errors appear beside each offending input. Authentication and ownership are checked before mutation, so a guest is redirected to login and another student cannot edit someone else's item.

### 4:01–5:31 — Server contract decisions

**Visual:** REST, Turbo Frames and status codes  
**Narration:** CampusFound follows Track B: standard RESTful HTML routes, with Turbo Frames and Turbo Streams where partial updates help. Resources use plural names: /items and /claims, with snake-case parameters. Successful creates and updates use a 302 redirect and a flash message. Validation failures return 422 and re-render the form with inline errors. Missing records return 404; signed-in users without permission receive 403; guests are redirected to login. There is no separate JSON API: HTML pages, form responses, Turbo Frame fragments, and one Turbo Stream response are the contract. That stream response approves or rejects a claim inline on an item page, replacing just that claim row and updating the flash. Pagination uses page and per_page, sorting is whitelisted to newest or oldest, and invalid filter values fall back safely. Strong parameters, bcrypt passwords, session-based login, owner-or-staff authorization, and model and database constraints work together. Related records are preloaded on list and detail queries.

### 5:31–6:40 — Key frontend decisions

**Visual:** Rails + Hotwire client summary  
**Narration:** On the client, Rails renders semantic HTML and Turbo makes it feel immediate. The items index and claims index are wrapped in Turbo Frames: changing a filter, sort, or page replaces only the results frame and advances the URL. A small Stimulus search controller submits filter selects automatically. A form validation controller mirrors the HTML constraints for client-side feedback, focuses the first invalid field, and lets the server remain authoritative. Turbo provides loading and disabled-submit feedback, while a small feedback controller handles focus restoration, request-error panels, and retry. Claims can be reviewed inline with a Turbo Stream. The layout is responsive and uses labelled controls, visible focus styles, a skip link, and empty and error states. The system tests exercise these choices in a real browser.

### 6:40–7:06 — Live demo: login, directory and filters

**Visual:** Running app: login and items list with filters  
**Narration:** Now let me show the running application. I will sign in as Maya Chen using the seeded demo account. The home page shows the shared item directory. I can filter by type, status or category, search by keyword, and change the sort order. The list updates inside the Turbo Frame, while the URL changes so the view can be refreshed or shared.

### 7:06–7:34 — Live demo: create item, client validation

**Visual:** Running app: new item form with validation feedback  
**Narration:** Next, I post a new item. I choose Found, but I submit the form with the title and description empty. Client-side validation shows messages beside the required fields and focuses the title. Now I fill in the details: a green canvas tote bag in Accessories, found at the Main Library study area, with a short description. The form is ready to submit.

### 7:34–7:48 — Live demo: item detail and success

**Visual:** Running app: newly created item detail  
**Narration:** The item is created and I land on its detail page with a success notice. The page shows the item, its owner, and its claims. My item appears in the list as a Found report with Open status.

### 7:48–8:15 — Live demo: inline claim review

**Visual:** Running app: approving a claim with a Turbo Stream  
**Narration:** Claims are where the workflow closes the loop. I open the seeded black umbrella, owned by Maya, which has a pending claim from Liam. The item owner sees Approve and Reject actions right on the claim row. I click Approve. A Turbo Stream request updates only that row and the flash message; there is no full page reload. The claim now reads Approved.

### 8:15–9:05 — Test suite

**Visual:** Terminal output slide with Rails and browser tests  
**Narration:** The project is covered by automated tests. The Rails test suite covers models, authentication, authorization, every HTML route, validation failures, not found and forbidden responses, pagination, filters, sorting, and database constraints. The latest run reports 87 runs and 483 assertions, with zero failures and zero errors. A separate headless Chrome system suite covers the main user journeys and checks that normal browser flows do not produce console errors or warnings. It reports 15 runs and 100 assertions, all passing. RuboCop, Brakeman and bundler-audit are part of the CI entry point, and a fresh clone was verified.

### 9:05–9:48 — What I would improve next

**Visual:** Next steps and closing  
**Narration:** What would I improve next? First, richer notifications: tell a claimant when their claim is approved or rejected, and tell the owner when a new claim arrives. Second, image uploads for lost and found items, with safe storage and alt text. Third, stronger account flows such as password reset and staff-managed accounts. Fourth, deployment configuration, backups and monitoring for production. Fifth, expand browser tests to cover mobile layouts and more error paths. The core is complete: people can post items, find them, and review claims in one shared system. Thank you for watching.

## Production notes

- Slides and diagrams are 1600×900 browser-rendered frames; live-demo clips are Playwright recordings of the running Rails app at `http://127.0.0.1:3000` with the seeded development database.
- The live demo signs in as Maya Chen, filters the directory by Found and Oldest first, shows client-side validation errors on an empty new-item form, creates the item `Green canvas tote bag`, and approves Liam Patel's pending claim on `Black foldable umbrella` inline through a Turbo Stream.
- Test values shown in the video match the saved runs: `docs/test-run.txt` (87 runs, 483 assertions, 0 failures, 0 errors) and `docs/task7-system-test-run.txt` (15 runs, 100 assertions, 0 failures, 0 errors).
- Narration was recorded by Xu Peixiang from `docs/task8-voiceover-script.md`; the audio was lightly retimed and level-normalised for the final runtime.
