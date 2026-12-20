# Task 7 — Implemented Screens

The client is the Rails + Turbo application in this repository. Screenshots
were captured from the seeded development app with headless Chrome in a
1440×1200 browser window (1416×1045 viewport unless noted). Image files are in
[`docs/screenshots/task7/`](screenshots/task7/).

| # | Screen | Route(s) | Task 7 evidence |
|---|---|---|---|
| 1 | Log in | `GET /login` | Client-side required/email validation; server alert on invalid credentials; demo accounts listed in README |
| 2 | Item list / home | `GET /` | Hero CTA, `items_list` frame with search, filters, sort, pagination, loading/empty states, focus restoration |
| 3 | Item detail | `GET /items/:id` | Related claims list, Approve/Reject inline actions for owner/staff, edit/delete actions |
| 4 | Item create / edit form | `GET /items/new`, `GET /items/:id/edit` | Client validation messages, inline server errors, aria wiring, submit state; shared form partial |
| 5 | Claims list | `GET /claims` | `claims_list` frame with status/item/sort filters and pagination |
| 6 | Claim detail | `GET /claims/:id` | Related item and claimant, status, edit/withdraw actions and confirmation |
| 7 | Mobile item list | `GET /` at 390×844 | Responsive header, hero and stacked form controls; no horizontal overflow |
| 8 | Request error state | frame refresh failure | Readable error panel and Retry action |

## Screenshot gallery

### 1. Log in

![Login screen](screenshots/task7/01-login.png)

### 2. Item list / home

![Items list](screenshots/task7/02-items-list.png)

### 3. Item detail with related claims

![Item detail](screenshots/task7/03-item-detail.png)

### 4. Item form with client-side validation

![Item form validation](screenshots/task7/04-item-form-validation.png)

### 5. Claims list

![Claims list](screenshots/task7/05-claims-list.png)

### 6. Claim detail

![Claim detail](screenshots/task7/06-claim-detail.png)

### 7. Item list at a 390px mobile viewport

![Mobile items list](screenshots/task7/07-items-list-mobile.png)

### 8. Request error state with Retry

![Request error panel](screenshots/task7/08-request-error.png)

The claim-specific form and item edit screens reuse the same form partials
and validation/feedback behavior; the system tests exercise both create and
edit paths for items and claims.
