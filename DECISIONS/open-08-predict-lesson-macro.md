<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-08 `./prove dev gen` copies `{{lesson …}}` into PREDICT-ANSWERS.md unexpanded

Status: engine side triaged 2026-12-08, nothing engine-side open (verified) ("Engine owner triage (Mastery pre-flight, 2026-12-08)", below); earlier status: engine requests resolved 2026-12-01 by the engine owner ("Engine owner resolution", below; deferred items carry a line estimate); open (engine owner). Not blocking. Recorded 2026-12-01 by the chapter 08 integrator.

## Evidence

`./prove dev gen` on 2026-12-01 wrote `solutions/chapters/08-induction/PREDICT-ANSWERS.md` with the COMMIT feedback of 08-02 (commit a, choice x) and 08-06 (commit a, choice z) as `… as {{lesson 07-05}} showed …` and `In {{lesson 05-02}}, …`: the macro is copied as raw text into a Markdown file that learners read outside the site. The site renders the same feedback as a lesson link. Other chapters have the same raw text today (`grep -c '{{lesson' solutions/chapters/*/PREDICT-ANSWERS.md`: 04 has 1, 06 has 4).

## What the chapter does now

Chapter 08 writes lesson references inside COMMIT `prompt:` and `feedback:` lines as plain text ("lesson 07-05"), so `chapters/08-induction/PREDICT.md` and its answers file hold no `{{`. Prose outside COMMIT blocks uses `{{lesson …}}`.

## Request

Have the PREDICT generator expand `{{lesson NN-LL}}` to "NN-LL Title" (or to the lesson ID) in `PREDICT.md` and `PREDICT-ANSWERS.md`, or have `dev gen --check` flag a `{{` in a COMMIT prompt or feedback so authors write plain text.

## Engine owner resolution (2026-12-01, round 2)

Each engine request of this file, as answered by the engine owner. Deferred items carry the line estimate that owner ruling 0006 #24 requires; the engine measures 13,611 lines after this round (`AUDIT-LOG/engine.md`).

- **Request:** **Resolved.** The PREDICT generator writes `{{lesson NN-LL}}` as "NN-LL Title" in `PREDICT.md` and `PREDICT-ANSWERS.md`; `./prove dev gen` rewrote the files.

## Engine owner triage (Mastery pre-flight, 2026-12-08)

- Nothing engine-side open (checked 2026-12-08): every engine item of this file has its 2026-12-01 resolution above, none deferred; the "open (engine owner)" of the status line predates it.
