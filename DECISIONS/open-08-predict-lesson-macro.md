<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-08 `./prove dev gen` copies `{{lesson …}}` into PREDICT-ANSWERS.md unexpanded

Status: open (engine owner). Not blocking. Recorded 2026-12-01 by the chapter 08 integrator.

## Evidence

`./prove dev gen` on 2026-12-01 wrote `solutions/chapters/08-induction/PREDICT-ANSWERS.md` with the COMMIT feedback of 08-02 (commit a, choice x) and 08-06 (commit a, choice z) as `… as {{lesson 07-05}} showed …` and `In {{lesson 05-02}}, …`: the macro is copied as raw text into a Markdown file that learners read outside the site. The site renders the same feedback as a lesson link. Other chapters have the same raw text today (`grep -c '{{lesson' solutions/chapters/*/PREDICT-ANSWERS.md`: 04 has 1, 06 has 4).

## What the chapter does now

Chapter 08 writes lesson references inside COMMIT `prompt:` and `feedback:` lines as plain text ("lesson 07-05"), so `chapters/08-induction/PREDICT.md` and its answers file hold no `{{`. Prose outside COMMIT blocks uses `{{lesson …}}`.

## Request

Have the PREDICT generator expand `{{lesson NN-LL}}` to "NN-LL Title" (or to the lesson ID) in `PREDICT.md` and `PREDICT-ANSWERS.md`, or have `dev gen --check` flag a `{{` in a COMMIT prompt or feedback so authors write plain text.
