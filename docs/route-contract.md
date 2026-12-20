# CampusFound Route Contract (Track B)

Task 6 chooses **Track B: Rails + Turbo** (server-rendered HTML with Turbo
Frames). All response bodies are HTML forms/pages; there is no JSON API
envelope. Query and form parameter names are `snake_case`.

## Conventions

- Resources are plural: `/items`, `/claims`. Claim routes require a signed-in
  user; item index/show and `/up` are public.
- List responses use these Turbo Frames:
  - `items_list` on `GET /items`
  - `claims_list` on `GET /claims`
- The filter/sort form targets the list frame with `data-turbo-frame`; the
  frame contains the list and its pagination. A full-page request still
  contains the same frame, so Turbo can replace only the list.
- Mutations use standard Rails redirects (`302` on success) and re-render
  the form with `422 Unprocessable Entity` on validation failure. Field-level
  errors appear in `.form-errors` and the entered values are retained.
- `404` is returned for missing records; `403` is returned for an
  authenticated user who lacks permission; guests are redirected (`302`) to
  `/login`. The requested path is restored after login for GET/HEAD requests;
  guests attempting a mutating request return to `/` after login.
- Pagination uses Kaminari with `page` and `per_page` query parameters.
  `per_page` defaults to `10`, is capped at `50`, and invalid/missing values
  fall back safely. Page numbers are clamped to `1..10000`.
- `sort` is whitelisted: `newest` (default) or `oldest`; invalid values fall
  back to `newest`. Invalid filter values are ignored.
- No `turbo_stream` templates are part of this contract; success responses
  use the allowed `302` redirect form of the route contract.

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
| `PATCH /claims/:id` | update | claimant: `claim[message]`; owner/staff: `claim[status]` (`pending`/`approved`/`rejected`) | `302` to `/claims/:id` | `422` (validation or no permitted fields); `404`; `403`; `302` login |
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

## Error representation

Track B uses re-rendered HTML forms for field-level errors. The shared
`shared/_errors.html.erb` partial lists `object.errors.full_messages` inside
`.form-errors`; the same model object is passed back to `form_with`, which
retains the user's entered values. Invalid create/update requests return
`422`. Missing records return `404` with `public/404.html`; forbidden
authenticated actions return `403` with `shared/forbidden.html.erb`.

## Related documents

- [ER diagram](er-diagram.svg) / [data model](data-model.md)
- [Full test run output](test-run.txt)
- [Repository README](../README.md#route-reference-task-6)
