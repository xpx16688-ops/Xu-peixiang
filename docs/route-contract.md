# CampusFound Route Contract (Track B)

Task 6 chooses **Track B: Rails + Turbo** (server-rendered HTML with Turbo
Frames); Task 7 keeps this contract and adds the client interactions below.
All response bodies are HTML forms/pages or Turbo Stream fragments; there is
no JSON API envelope. Query and form parameter names are `snake_case`.

## Conventions

- Resources are plural: `/items`, `/claims`. Claim routes require a signed-in
  user; item index/show and `/up` are public.
- List responses use these Turbo Frames:
  - `items_list` on `GET /items`
  - `claims_list` on `GET /claims`
- The filter/sort form, the results and pagination all live inside the list
  frame (`items_list` / `claims_list`); the form targets its own frame with
  `data-turbo-frame`. A full-page request still contains the same frame, so
  Turbo replaces only the list and keeps its controls in sync.
- Mutations use standard Rails redirects (`302` on success) and re-render
  the form with `422 Unprocessable Entity` on validation failure. Field-level
  errors appear in `.form-errors` and next to each offending field, and the
  entered values are retained.
- `404` is returned for missing records; `403` is returned for an
  authenticated user who lacks permission; guests are redirected (`302`) to
  `/login`. The requested path is restored after login for GET/HEAD requests;
  guests attempting a mutating request return to `/` after login.
- Pagination uses Kaminari with `page` and `per_page` query parameters.
  `per_page` defaults to `10`, is capped at `50`, and invalid/missing values
  fall back safely. Page numbers are clamped to `1..10000`.
- `sort` is whitelisted: `newest` (default) or `oldest`; invalid values fall
  back to `newest`. Invalid filter values are ignored.
- Task 7 adds one `turbo_stream` response: inline claim review on an item
  detail page (`stream=claim_row`) replaces the claim row and updates
  `#flash` without a full page reload. All other successful mutations keep the
  `302` redirect form of the contract.

## Authentication routes

| Method and path | Parameters | Success | Failure |
|---|---|---|---|
| `GET /login` | — | `200` login form (signed-in users are redirected `302` to `/`) | — |
| `POST /login` | `email`, `password` | `302` to the stored return path or `/`; session created and regenerated | `422` login form with `Invalid email or password.` alert; entered email retained |
| `DELETE /logout` | — | `302` to `/`; session reset | — |

## Items

Signed-out visitors may `GET /items` and `GET /items/:id`. All mutations
require login. Editing/updating/deleting requires the item owner or a
`staff` user.

| Method and path | Action | Example request / parameters | Success | Failure |
|---|---|---|---|---|
| `GET /` | items index | — | `200` home page | — |
| `GET /up` | health | — | `200` | `500` on boot failure |
| `GET /items` | index | `GET /items?q=umbrella&kind=lost&status=open&category=Accessories&sort=oldest&page=1&per_page=10` | `200`; `items_list` frame | invalid values fall back |
| `GET /items/:id` | show | `GET /items/1` | `200` item page | `404` |
| `GET /items/new` | new | `GET /items/new` | `200` form | `302` to `/login` |
| `POST /items` | create | fields: `title`, `description`, `kind`, `category`, `location`, `occurred_on` | `302` to `/items/:id` | `422` form with errors and retained input; `302` to `/login` |
| `GET /items/:id/edit` | edit | `GET /items/1/edit` | `200` form | `404`; `302` login; `403` non-owner student |
| `PATCH /items/:id` | update | fields above plus `status` (`open`/`claimed`/`resolved`) | `302` to `/items/:id` | `422`; `404`; `403`; `302` login |
| `DELETE /items/:id` | destroy | `DELETE /items/1` | `302` to `/items` (claims cascade) | `404`; `403`; `302` login |

Example create parameters:

```text
item[title]=Lost headphones
item[description]=Black over-ear headphones in a grey case.
item[kind]=lost
item[category]=Electronics
item[location]=Main Library
item[occurred_on]=2026-12-20
```

`user_id` is assigned from the signed-in user and `status` is forced to
`open` on create; neither can be spoofed in the create payload. On update,
`status` is permitted for the owner or staff; `user_id` is never permitted.

## Claims

Every claim route requires login. Any signed-in user may read claims; a
claimant may edit their own message and withdraw their claim; the item owner
or staff may approve/reject (update `status`); staff may withdraw as a
moderation action. An unrelated signed-in user receives `403` for
edit/update/delete.

| Method and path | Action | Example request / parameters | Success | Failure |
|---|---|---|---|---|
| `GET /claims` | index | `GET /claims?status=pending&item_id=1&sort=newest&page=1&per_page=10` | `200`; `claims_list` frame | `302` to `/login` if guest |
| `GET /claims/:id` | show | `GET /claims/1` | `200` claim page | `404`; `302` login |
| `GET /claims/new` | new | `GET /claims/new?item_id=1` | `200` form | `302` login |
| `POST /claims` | create | fields: `item_id`, `message` (claimant is the signed-in user) | `302` to `/claims/:id` | `422` form with errors/retained input; `302` login |
| `GET /claims/:id/edit` | edit | `GET /claims/1/edit` | `200` form (claimant sees message; owner/staff sees status) | `404`; `403`; `302` login |
| `PATCH /claims/:id` | update | claimant: `claim[message]`; owner/staff: `claim[status]` (`pending`/`approved`/`rejected`). Claim-row Approve/Reject buttons also send `stream=claim_row`. | `302` to `/claims/:id`; for `stream=claim_row` with Turbo Stream Accept: `200` replaces `claim_#{id}` and updates `#flash` | `422` (validation or no permitted fields); `404`; `403`; `302` login |
| `DELETE /claims/:id` | destroy | `DELETE /claims/1` | `302` to `/claims` | `404`; `403` (not claimant/staff); `302` login |

Example create parameters:

```text
claim[item_id]=1
claim[message]=I saw a similar umbrella at the library front desk.
```

`claimant_id` is assigned from the signed-in user and is never accepted from
request parameters. A second claim by the same claimant for the same item is
rejected by both the model validation and the unique `(item_id, claimant_id)`
database index. The item owner cannot claim their own item.

### Inline claim review (Task 7)

On `GET /items/:id`, an item owner or staff sees Approve/Reject buttons for
pending claims. Those buttons submit `PATCH /claims/:id` with
`claim[status]` and `stream=claim_row`. The controller verifies the same
permissions as the HTML route and, when `stream=claim_row` is present,
responds with Turbo Stream `<turbo-stream action="replace"
target="claim_#{id}">` containing the re-rendered `claims/_row` partial plus
`<turbo-stream action="update" target="flash">`. The non-stream claim edit
form and claim show actions still return `302` on success and `422` with inline
errors on failure. Unauthorized stream requests still return `403`.

## Error representation

Track B uses re-rendered HTML forms for field-level errors. The shared
`shared/_errors.html.erb` partial lists `object.errors.full_messages` inside
`.form-errors`; each form also renders `ApplicationHelper#field_error` next to
the offending input with `aria-invalid` / `aria-describedby` wiring via
`field_aria`. The same model object is passed back to `form_with`, which
retains the user's entered values. Invalid create/update requests return
`422`. Missing records return `404` with `public/404.html`; forbidden
authenticated actions return `403` with `shared/forbidden.html.erb`.

## Client interaction contract (Task 7)

- Client-side field validation is progressive enhancement in
  `form_validation_controller.js`: required/limit checks mirror the HTML
  constraints, show English messages beside the field, and focus the first
  invalid field. Server validation remains authoritative and renders the
  inline server errors above.
- `app_feedback_controller.js` listens only to Turbo events. It disables
  submit buttons while a submission is in flight (Turbo restores button text
  from `data-turbo-submits-with`), restores focus to the edited control after
  a frame render (or the results heading for pagination/retry), and shows the
  shared `shared/_request_error` panel with a Retry button on fetch errors,
  frame-missing responses, and 5xx responses. For 5xx responses the current
  page/form is preserved instead of being replaced by Turbo's error page, and
  Retry works for forms, frames and link navigations.
- Loading state is provided by Turbo's `aria-busy` / `busy` attributes on the
  list frame, styled by `.frame-loading` inside `items_list` and
  `claims_list`. Empty lists render `.empty-state`.
- All client requests go through Rails controllers and Turbo responses; the
  Stimulus controllers do not issue hand-written `fetch` calls or parse server
  responses. The one exception in tests is a deliberate temporary `fetch`
  override used to simulate a network failure.

## Related documents

- [ER diagram](er-diagram.svg) / [data model](data-model.md)
- [Full test run output](test-run.txt)
- [Task 7 screens](task7-screens.md) / [walkthrough](task7-walkthrough.md)
- [Repository README](../README.md#route-reference-task-6)
