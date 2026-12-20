# Task 7 — Manual Walkthrough Record

**Environment:** Windows 11, Ruby 4.0.10, Rails 8.1.4.1, Node.js 26.15.0,
Chrome 158 headless, SQLite. Desktop checks: 1440×1000; tablet 768×1000;
mobile emulation: 390×844. Data: seeded development app (3 users, 4 items,
4 claims).

The walkthrough was executed in a live headless-Chrome session against the
development server; the headless-Chrome system suite replays the same flows at
`test/system/campus_found_flow_test.rb`. Screenshots are indexed in
[`task7-screens.md`](task7-screens.md).

| Screen / route | Action | Expected outcome | Observed result |
|---|---|---|---|
| Login `/login` | Enter `maya@example.edu` / `password123`, click **Log in** | Home page, success notice, header shows `Maya Chen` and **Log out** | Passed: `Signed in successfully.` appeared; home rendered 4 seeded items; header showed Maya Chen. |
| Home `/` | Login as a user and click **Post an item** | New item form opens | Passed: `/items/new` opened from the hero CTA. |
| Home `/` | Choose Type = Found in the filter | One matching card, focus returns to Type, URL advances to the query | Passed in system test: `.item-card` count 1; `#kind` focused; frame still `items_list`. |
| Home `/` | Choose Sort = Oldest first | List re-orders in the frame and URL contains `sort=oldest`, focus stays on the sort control | Passed: URL had `sort=oldest`; `#sort` was focused. |
| Home `/` | Click **Clear filters** after filtering | All items return, controls reset, Clear link disappears, focus moves to results heading | Passed: 2 fixture items returned in the system test; Keyword empty; `#items_results_heading` focused. |
| Home `/` with `per_page=1` | Click Next in pagination | Next page loads inside `items_list` without a page reload | Passed: URL contains `page=2`; JS marker persisted; frame still populated. |
| Item form `/items/new` | Click **Create item** with empty required fields | Client-side inline messages next to required fields; no submit; focus on first invalid field | Passed: `This field is required.` errors shown for Title/Category/Location/Description in live walkthrough; no item created. |
| Item form `/items/new` | Fill Title, Type, Category, Location, Description and submit | New item is created; success notice; item detail screen; no browser reload under Turbo Drive | Passed in system test: `Item was successfully created.`; JS marker survived navigation; `Post an item` flow from home works. |
| Item edit `/items/:id/edit` | Submit an invalid server-side edit (HTTP-level required check) | `422` re-render with server message next to Title and `aria-invalid`; other values retained | Passed: `Title can't be blank` next to Title; Location retained; invalid title not saved. |
| Item edit `/items/:id/edit` | Change title and save | Success notice and updated detail page; delete action available | Passed in system test: `Item was successfully updated.` and new title shown. |
| Item detail `/items/:id` | Click **Delete**, cancel first, then confirm | Confirmation is requested; confirming returns to item list, shows deletion notice, item disappears | Passed: confirm dialog was accepted in system test; redirected to `/items`; success notice; item absent; JS marker persisted. |
| Item detail `/items/:id` | As claimant, click **Submit a claim**, fill message, submit | Claim form opens with the item preselected; success notice; claim detail screen | Passed: `Claim was successfully submitted.`; new claim persisted for Sam; redirect to claim show. |
| Item detail `/items/:id` | As item owner, click **Approve** on a pending claim | Claim row changes to Approved and flash updates without a full reload | Passed: `#claim_<id>` replaced via Turbo Stream; `Approved` shown; `Claim was successfully updated.`; JS marker persisted. |
| Item detail `/items/:id` | Trigger a full-page form submit that receives a server 500, then click Retry | Current form stays visible with readable error, button re-enabled; retry succeeds | Passed in system test: home/form DOM stayed, no replaced error page, Retry created the item and showed success. |
| Home `/` | Click an item link while its navigation fails (network or 500), then click Retry | Error panel stays readable; Retry follows the link to the detail page | Passed in system tests for both failures: page remained on home after failure, Retry reached the destination item heading and URL. |
| Claim form `/claims/new` | Duplicate claim submitted as the same claimant | 422 with the error next to the Item select and `aria-invalid` | Passed in request tests and browser system test: `Claimant has already submitted a claim for this item` appeared at `#claim_item_id_error`. |
| Claim detail `/claims/:id` | As claimant, click **Edit**, change message, save | Server updates message and shows success notice | Passed: `Claim was successfully updated.`; updated message visible. |
| Claim detail `/claims/:id` | Click **Withdraw**, confirm | Confirmation dialog; redirect to claims list; success notice; claim deleted | Passed: `Claim was successfully withdrawn.`; claim absent. |
| Item detail `/items/:id` | View related claims as a signed-in user | Claim rows, claimant names and statuses are shown with the item | Passed in screenshots 03 and 06; request tests cover guest login prompt and authenticated claim rendering. |
| List frame | Trigger a delayed list refresh | Frame exposes `aria-busy`, visible “Updating items…” status, then results | Passed in system test with a delayed fetch: busy frame and visible `.frame-loading` were observed before results. |
| List frame | Simulate a network failure, then click **Retry** | Readable error panel appears with Retry; Retry refetches, clears the panel, and returns focus to the results heading | Passed in system test and live capture: `.request-error` read “We could not reach the server…”; Retry restored results, hid the panel, and focused `#items_results_heading`. |
| List frame pagination | Click Next on the item frame | Results update without reload; focus moves to the results heading | Passed: marker persisted, URL contained `page=2`, and `#items_results_heading` was focused. |
| Inline claim review | Approve a claim row | Row updates; focus moves to the new status text rather than being lost with the removed button | Passed: `[data-stream-focus-fallback]` (Approved status) was focused after the Turbo Stream replacement. |
| Responsive layout | Visit items index, item detail, item form, claims index, claim detail at 1440 / 768 / 390 widths | No horizontal overflow; forms/cards remain usable | Passed: `scrollWidth <= innerWidth` for all 15 page/width combinations; mobile screenshot 07 at 390×844. |
| Browser console | Login, filter, visit item detail, Post an item form, claims list, and sign out | No console errors or warnings during normal flows | Passed: system test and live capture collected no `SEVERE`/`WARNING` Chrome log entries in normal flows. Expected network logs for deliberate 422 and simulated-failure tests are discussed in verification notes. |

Run the automated version:

```powershell
ruby bin/rails test
ruby bin/rails test:system
```
