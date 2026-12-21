# CampusFound — Task 8 voiceover recording script

**Project:** CampusFound  
**Presenter:** Xu Peixiang  
**Total script:** 12 segments · 1,153 words · target video length 7:30–9:20  
**Final target:** 5–10 minutes, English voice, screen recording of the running application

## How to record

- Read only the text under **SAY**. Do not read titles, target times, visual notes, or file names.
- Record as **12 separate files** using the file names in the table. If you prefer one take, keep the same order and leave about 2 seconds of silence between segments.
- Leave **0.5–1 second of silence** at the start and **1 second** at the end of every file. WAV or MP3 is fine; phone voice notes are fine.
- Speak naturally and clearly at about 135–150 words per minute. You do not need to match the target seconds exactly — I will re-time the video to your recordings and re-record the live-app clips if needed.
- If you make a mistake, re-record only that segment. Natural delivery is more important than being perfect.
- When finished, put the files in `C:\Users\24279\Desktop\Xu_Peixiang_Task8\voice_recordings` or send them to me.

## Segment overview

| # | File name | Scene | Target | Visual |
|---|---|---|---|---|
| 01 | `01_title.wav` | Title and introduction | 17–24 s | Title slide |
| 02 | `02_problem.wav` | Problem and target users | 33–42 s | Problem slide with the CampusFound item directory |
| 03 | `03_data.wav` | Data model and ER diagram | 62–76 s | Video-friendly ER diagram |
| 04 | `04_flow.wav` | One request flow: creating an item | 60–74 s | Request flow diagram |
| 05 | `05_server.wav` | Server contract decisions | 68–84 s | REST, Turbo Frames and status codes |
| 06 | `06_frontend.wav` | Key frontend decisions | 50–63 s | Rails + Hotwire client summary |
| 07 | `07_demo_login_filter.wav` | Live demo: login, directory and filters | 21–28 s | Running app: login and items list with filters |
| 08 | `08_demo_item_validation.wav` | Live demo: create item, client validation | 22–29 s | Running app: new item form with validation feedback |
| 09 | `09_demo_item_created.wav` | Live demo: item detail and success | 12–18 s | Running app: newly created item detail |
| 10 | `10_demo_claim_review.wav` | Live demo: inline claim review | 22–29 s | Running app: approving a claim with a Turbo Stream |
| 11 | `11_tests.wav` | Test suite | 40–52 s | Terminal output slide with Rails and browser tests |
| 12 | `12_improvements.wav` | What I would improve next | 36–48 s | Next steps and closing |

## Full script

### 01 · Title and introduction

**File:** `01_title.wav` · **Target:** 17–24 s · **Screen:** Title slide

**SAY:**

Hello, I'm Xu Peixiang, and this is my final walkthrough of CampusFound: a campus lost-and-found board built with Rails, Hotwire and SQLite. I will cover the problem, the data model, one request flow, the server and frontend decisions, a live demo, tests, and next improvements.

### 02 · Problem and target users

**File:** `02_problem.wav` · **Target:** 33–42 s · **Screen:** Problem slide with the CampusFound item directory

**SAY:**

At school, lost-and-found messages are scattered across chat groups, noticeboards and social posts. They become outdated, get duplicated, and rarely record whether an item ever found its way home. CampusFound gives the campus one shared place to post lost and found reports, search for matches, and track claims from submission to resolution. The target users are students, faculty and staff who lose or find things, plus the lost-and-found desk staff who help verify ownership. The core user stories are: post an item, find an item, and review a claim.

### 03 · Data model and ER diagram

**File:** `03_data.wav` · **Target:** 62–76 s · **Screen:** Video-friendly ER diagram

**SAY:**

The application stores three entities. This is the same model as the ER diagram in the documentation. A User has a name, a normalized unique email, a role of student or staff, and a password digest. An Item belongs to a user and carries a title, description, kind: lost or found, category, location, date, and status: open, claimed, or resolved. A Claim belongs to one item and one claimant, and carries a message and a status: pending, approved, or rejected. All three foreign keys use ON DELETE CASCADE at the database level. The database also enforces check constraints for the roles and status values, a normalized unique email index, and a unique index on item plus claimant, so one person cannot submit two claims for the same item. A model validation also prevents an owner from claiming their own item. Indexes support the filters and sorts used by the lists, including kind, status, category, created_at and item_id. The claim count on a card is computed when needed, not stored twice.

### 04 · One request flow: creating an item

**File:** `04_flow.wav` · **Target:** 60–74 s · **Screen:** Request flow diagram

**SAY:**

Let me follow one feature from browser to database: creating an item. The user submits the form on the new item page. Because this is a server-rendered Rails and Turbo application, Turbo sends a form request to POST /items. The router reaches ItemsController#create. The controller assigns the item to the signed-in user and permits only title, description, kind, category, location, and occurred on; it ignores user_id and forces the starting status to open. The Item model validates required fields and the allowed kind and status. If everything is valid, ActiveRecord saves the row to SQLite, and the controller redirects to the item page with a success notice. If a validation fails, nothing is saved: the form is re-rendered with HTTP 422, the entered values stay in place, and field-level errors appear beside each offending input. Authentication and ownership are checked before mutation, so a guest is redirected to login and another student cannot edit someone else's item.

### 05 · Server contract decisions

**File:** `05_server.wav` · **Target:** 68–84 s · **Screen:** REST, Turbo Frames and status codes

**SAY:**

CampusFound follows Track B: standard RESTful HTML routes, with Turbo Frames and Turbo Streams where partial updates help. Resources use plural names: /items and /claims, with snake-case parameters. Successful creates and updates use a 302 redirect and a flash message. Validation failures return 422 and re-render the form with inline errors. Missing records return 404; signed-in users without permission receive 403; guests are redirected to login. There is no separate JSON API: HTML pages, form responses, Turbo Frame fragments, and one Turbo Stream response are the contract. That stream response approves or rejects a claim inline on an item page, replacing just that claim row and updating the flash. Pagination uses page and per_page, sorting is whitelisted to newest or oldest, and invalid filter values fall back safely. Strong parameters, bcrypt passwords, session-based login, owner-or-staff authorization, and model and database constraints work together. Related records are preloaded on list and detail queries.

### 06 · Key frontend decisions

**File:** `06_frontend.wav` · **Target:** 50–63 s · **Screen:** Rails + Hotwire client summary

**SAY:**

On the client, Rails renders semantic HTML and Turbo makes it feel immediate. The items index and claims index are wrapped in Turbo Frames: changing a filter, sort, or page replaces only the results frame and advances the URL. A small Stimulus search controller submits filter selects automatically. A form validation controller mirrors the HTML constraints for client-side feedback, focuses the first invalid field, and lets the server remain authoritative. Turbo provides loading and disabled-submit feedback, while a small feedback controller handles focus restoration, request-error panels, and retry. Claims can be reviewed inline with a Turbo Stream. The layout is responsive and uses labelled controls, visible focus styles, a skip link, and empty and error states. The system tests exercise these choices in a real browser.

### 07 · Live demo: login, directory and filters

**File:** `07_demo_login_filter.wav` · **Target:** 21–28 s · **Screen:** Running app: login and items list with filters

**SAY:**

Now let me show the running application. I will sign in as Maya Chen using the seeded demo account. The home page shows the shared item directory. I can filter by type, status or category, search by keyword, and change the sort order. The list updates inside the Turbo Frame, while the URL changes so the view can be refreshed or shared.

### 08 · Live demo: create item, client validation

**File:** `08_demo_item_validation.wav` · **Target:** 22–29 s · **Screen:** Running app: new item form with validation feedback

**SAY:**

Next, I post a new item. I choose Found, but I submit the form with the title and description empty. Client-side validation shows messages beside the required fields and focuses the title. Now I fill in the details: a green canvas tote bag in Accessories, found at the Main Library study area, with a short description. The form is ready to submit.

### 09 · Live demo: item detail and success

**File:** `09_demo_item_created.wav` · **Target:** 12–18 s · **Screen:** Running app: newly created item detail

**SAY:**

The item is created and I land on its detail page with a success notice. The page shows the item, its owner, and its claims. My item appears in the list as a Found report with Open status.

### 10 · Live demo: inline claim review

**File:** `10_demo_claim_review.wav` · **Target:** 22–29 s · **Screen:** Running app: approving a claim with a Turbo Stream

**SAY:**

Claims are where the workflow closes the loop. I open the seeded black umbrella, owned by Maya, which has a pending claim from Liam. The item owner sees Approve and Reject actions right on the claim row. I click Approve. A Turbo Stream request updates only that row and the flash message; there is no full page reload. The claim now reads Approved.

### 11 · Test suite

**File:** `11_tests.wav` · **Target:** 40–52 s · **Screen:** Terminal output slide with Rails and browser tests

**SAY:**

The project is covered by automated tests. The Rails test suite covers models, authentication, authorization, every HTML route, validation failures, not found and forbidden responses, pagination, filters, sorting, and database constraints. The latest run reports 87 runs and 483 assertions, with zero failures and zero errors. A separate headless Chrome system suite covers the main user journeys and checks that normal browser flows do not produce console errors or warnings. It reports 15 runs and 100 assertions, all passing. RuboCop, Brakeman and bundler-audit are part of the CI entry point, and a fresh clone was verified.

### 12 · What I would improve next

**File:** `12_improvements.wav` · **Target:** 36–48 s · **Screen:** Next steps and closing

**SAY:**

What would I improve next? First, richer notifications: tell a claimant when their claim is approved or rejected, and tell the owner when a new claim arrives. Second, image uploads for lost and found items, with safe storage and alt text. Third, stronger account flows such as password reset and staff-managed accounts. Fourth, deployment configuration, backups and monitoring for production. Fifth, expand browser tests to cover mobile layouts and more error paths. The core is complete: people can post items, find them, and review claims in one shared system. Thank you for watching.

## Pronunciation notes

- **CampusFound** = campus found · **Hotwire** = hot-wire · **Turbo** = TUR-boh · **Stimulus** = STIM-yuh-lus
- **SQLite** = ess-cue-light or sequel-lite; either is fine, stay consistent · **ActiveRecord** = Active Record
- **schema** = SKEE-muh · **RESTful** = rest-ful · **HTML** = aitch-tee-em-el · **status** = STAY-tus
- **422** = four-twenty-two · **403** = four-oh-three · **404** = four-oh-four · **302** = three-oh-two
- **claim** = klaym · **claimant** = KLAY-munt

## After recording

Send me the files (or put them in the `voice_recordings` folder). I will align each segment to the screen scenes, re-record the live-demo timing that changes, export the final MP4, and update the README and Task 8 submission checklist with the video link.
