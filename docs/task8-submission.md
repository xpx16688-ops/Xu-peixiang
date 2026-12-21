# Task 8 — final submission record

Repository: <https://github.com/xpx16688-ops/Xu-peixiang>

Video walkthrough (8:07, English): {{VIDEO_URL}}

## Deliverables

| Task 8 requirement | Status | Evidence |
|---|---|---|
| Final state on `main`, clean history | Done | final Task 8 verification commit on `main` |
| No secrets committed | Done | `.env` is ignored; only `.env.example` is tracked |
| Working application from a fresh clone with seed data | Done | fresh-clone setup and test run recorded below |
| Server tests green | Done | `docs/test-run.txt`: 87 runs, 483 assertions, 0 failures, 0 errors |
| Browser/system tests green | Done | `docs/task7-system-test-run.txt`: 15 runs, 100 assertions, 0 failures, 0 errors |
| README setup/run/test commands | Done | README Prerequisites, Setup, Run, Test and checks |
| Project brief | Done | `PROJECT_BRIEF.md` and `docs/CampusFound_Project_Brief.pdf` |
| ER diagram and data model | Done | `docs/er-diagram.png`, `docs/data-model.md` |
| Route reference | Done | `docs/route-contract.md` and README route reference |
| Implementation screens / manual record | Done | `docs/task7-screens.md`, `docs/task7-walkthrough.md`, screenshots |
| 5–10 minute English walkthrough with voice | Done | 8:07 video, 1600×900, English narration; link above |
| Required video order | Done | problem → data model → request flow → server contract → frontend → live demo + validation error → tests → improvements (`docs/task8-video-script.md`) |
| Running-app demonstration, not slides only | Done | live demo: login/filter/sort, client validation error, create item, inline claim approval |
| Unlisted video link opens without access request | Pending link | Replace this line and the README link after uploading the MP4 |

## Video script and production

The full scene-by-scene narration, timing and visuals are in
[task8-video-script.md](task8-video-script.md).

- Length: 8:07 (487 s), within the 5–10 minute requirement.
- Format: 1600×900 H.264 video with AAC audio.
- Presenter/narration: English neural TTS voice `en-US-AriaNeural`.
- Screen content: browser-rendered architecture/diagram scenes plus Playwright recordings of the live Rails + Hotwire app against the seeded development database.
- Live demo: login as Maya Chen → filter Type=Found and sort Oldest first → empty new-item form shows client validation errors → fill the form and create `Green canvas tote bag` → open `Black foldable umbrella` and approve Liam's pending claim inline with a Turbo Stream.
- Tests shown: Rails 87 runs / 483 assertions; headless-Chrome system suite 15 runs / 100 assertions.

## Teams submission text

Project repository:
https://github.com/xpx16688-ops/Xu-peixiang

Video walkthrough (8:07, English, unlisted):
{{VIDEO_URL}}

## Final local checks

```sh
# from the repository root
ruby bin/rails test
ruby bin/rails test:system
ruby bin/ci
```

- `ruby bin/rails test`: 87 runs, 483 assertions, 0 failures, 0 errors, 0 skips.
- `ruby bin/rails test:system`: 15 runs, 100 assertions, 0 failures, 0 errors, 0 skips.
- `ruby bin/ci`: test suite, seeds, system tests, RuboCop, Brakeman, bundler-audit and npm audit pass (`docs/task8-ci-run.txt`).
- Fresh clone setup and tests verified on 2026-12-21.
