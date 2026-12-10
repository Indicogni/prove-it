<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-11 Chapter 11 integrator: what the chapter waits on, and restore notes

Status: engine side triaged 2026-12-08, nothing engine-side open (verified) ("Engine owner triage (Mastery pre-flight, 2026-12-08)", below); earlier status: §2 restore chapter applied 2026-12-01 (fixer round 3, below). Engine requests resolved 2026-12-01 by the engine owner ("Engine owner resolution", below; deferred items carry a line estimate); integrator requests resolved 2026-12-01 by the integrator ("Integrator resolution", below); open (engine owner: §1, §2; site owner: §3; global data owner: §4). Not blocking for the prose or the site build; §1 is blocking for `--reference` on the 15 items listed there. Recorded 2026-12-01 by the chapter 11 integrator. Site requests resolved 2026-12-01 by the site owner (3, 5; a note under each).

## 1. Construct rows (integrator of the global schedule, engine owner)

**Evidence.** `./prove check <ID> --reference` on 2026-12-01 fails check 12 only, on rows that no lesson schedules yet:

| Item | First refusal |
|---|---|
| 11-01-ex1 | `2 * delay` (`«term_*_»`) |
| 11-01-ex2 | `cost ≤ balance` (`«term_≤_»`) |
| 11-01-ex2m, 11-04-ex1, 11-04-ex2m | `n + 1` (`«term_+_»`) |
| 11-02-ex2 | `balance + amount` (`«term_+_»`) |
| 11-04-ex2, 11-06-ex2 | `«term_≤_»` |
| 11-05-ex3 | `w.checking + w.savings + w.inTransit` (`«term_+_»`) |
| 11-06-ex2m | `n % 2` (`«term_%_»`) |
| 11-mx, 11-review, 11-ai1 | `«term_+_»` |
| 11-gate | `cars < capacity` (`«term_<_»`), `Nat × Nat` (`«term_×_»`) |
| 11-gate-twin | `cost + reserve` (`«term_+_»`) |

The registry entries exist (`DECISIONS/open-01-construct-rows.md`, engine half resolved); the schedule rows and the library constants of `DECISIONS/open-11-construct-rows.md` and `DECISIONS/open-11-04-constructs.md` do not. The gate builder's scratch run with the rows added passed every one of these items (`AUDIT-LOG/11.md`).

**Request.** Land the rows in `generated/schedule.constructs.json` and `chapters/01-values-types-functions/chapter.json` (operators at 01-02 and 01-00), and the chapter 11 constants in `chapters/11-stuck/chapter.json`, in one change. Then rerun the table above with `--reference`; each should print "goal met: pass".

## 2. Answers items and `--reference` (engine owner)

Same cause as `DECISIONS/open-07-04-answers-reference.md`: a protected answer list or a `lesson` key makes `--reference` print "starter state: no answer yet", and `check --all` then counts the item as not met. The integrator converted 11-02-st, 11-04-st and 11-05-st to one string per question, as 11-01-st and 11-06-st already were, and the READMEs now ask for the exact form (case counts; extra spaces are ignored). Each protected `ANSWERS.toml` keeps the full list of accepted spellings and the `lesson` value in its header comment.

**Restore when resolved.** Copy the lists from the header comment of each `solutions/chapters/11-stuck/exercises/0{1,2,4,5}-st-*/ANSWERS.toml` back into the tables, add `lesson = "11-0N"`, and drop the "case counts" sentences from the 02-st and 05-st READMEs. 11-06-st keeps single strings (its header: the README fixes each form); it may add `"head✝"` beside `"head"` for `still_dagger`.

## 3. Backticks in lesson titles render literally (site owner)

**Evidence.** The built pages print the title's backticks as characters: `<h1>Find the lemma: hover, `#check`, the naming convention, `exact?`, Loogle` (11-03), `<title>Extract a lemma: top-down with `sorry` · 11-04 · Prove It` (11-04), and every `{{lesson 10-02}}` link reads "Deciders: `decide`, `Decidable`, `omega`". 02-05 has the same h1.

**What the chapter does now.** Nothing; the titles are the schedule's.

**Request.** Render inline code in titles, link texts and `<title>` (code spans in the h1 and links, plain text without backticks in `<title>`).

**Site owner, 2026-12-01: resolved.** As `open-09-title-backticks.md`.

## 4. Misconception tags tested outside their placements (global data owner, record only)

Three commits tag a misconception whose `site/misconceptions/M<n>.json` has no placement in that lesson: 11-04 commit (`misc=M7`, placed 03-03, 12-05, 41-03), 11-05 (`misc=M72`, placed 11-01), 11-06 (`misc=M44`, placed 10-01, 42-01). Each is a revisit by a distractor, which §4.9 allows; if the owner wants placements to list every revisit, add `{"lesson": "11-04", "note": "revisit"}` (and the 11-05, 11-06 rows) to the M files and the matching `chapter.json` entries in one change.

## 5. Fixer round 1 requests (engine owner, CI owner, chapter 10 owner)

- **CI does not read `cheats/`** (CI owner). `solutions/chapters/11-stuck/gate/cheats/C1`–`C6` and `gate/twin/cheats/C1`–`C6` are full learner files, each with a `WHAT.md` that states why it must fail. Nothing runs them. Request: a CI step that copies each `cheats/C<k>/<file>` over a scratch copy of the starter and asserts "goal not met" (with rows added, the reason in `WHAT.md`). Until then each cheat's walk command and verdict is recorded in `AUDIT-LOG/11.md`, fixer round 1.
- **"`omega` decides" in lesson 10-02** (chapter 10 owner, record only). Chapter 11 said "`omega` decides" linear arithmetic with `%` and `∣` by numerals; `demos/RemainderSplit.lean` pins a true claim of that shape that `omega` does not prove in one step (`3 ∣ n ∨ 3 ∣ n + 1 ∨ 3 ∣ 2 * n + 1`). Chapter 11's HINTS and the 06-ex2m `EXPLAIN.md` now say "usually proves". Lesson 10-02's wording about `omega`'s territory should be checked against the same demo; that is chapter 10's file, so this chapter does not edit it.
  **Chapter 10 fixer, 2026-12-01: resolved.** Lesson 10-02 never wrote "`omega` decides"; its "`omega`, opened" listed what `omega` reads, and `demos/OmegaTerritory.lean` began "What `omega` decides". Both now say `omega` usually proves a true claim of that kind, not always, citing `chapters/11-stuck/demos/RemainderSplit.lean`; CONCEPTS 10-02 says the same.
- **Misconception tags** (global data owner, replaces part of §4). Fixer round 1 retagged the 11-04 and 11-05 distractors that §4 listed with chapter-local tags (`sorry-voids-file`, `sorry-warning-count`, `bad-state-ignores-hypothesis`), so only the M44 note on 11-06 remains in §4's sense; commit b of 11-06 now carries `dagger-typed-as-dag`.
- **A generated message in a card** (site owner). §3.2 asks for at least one card per chapter from 04 on that shows a real Lean message next to an AI summary. Card `11-01-b` did, with the message typed by hand; the reviewers asked for no hand-typed message text, so it now refers to "omega's where-line naming a product". Cards render `q`/`a` with `renderInline`, and no fact field holds message text. Request: a fact field with the first error's text (for example `first_error_text`), or `{{output}}` in cards, so the card can quote the generated message again.

**Site owner, 2026-12-01: resolved.** "A generated message in a card": `{{output <key> lean}}` inside a card's `q` or `a` quotes Lean's first message from `generated/out/<key>.txt` inline, on the lesson, the review page and `cards.json`. 11-01-b can quote the real `omega` line.

## Integrator resolution (2026-12-01)

- **§1: resolved** (`open-11-construct-rows.md`).
- **§4: resolved for M44.** `{ "lesson": "11-06", "note": "revisit" }` is in `M44.json` and in 11-06's `misconceptions`. 11-04 and 11-05 no longer tag M7 or M72, so they need no placement.
- **§5 cheats: resolved.** `node scripts/ci/gate-attacks.mjs` copies every `cheats/C<k>` and `mutants/M<k>` folder that has a `WHAT.md` over the starter on a scratch copy and requires "goal not met" (in a `mutation` item, `mutants/` grades the statement and only `cheats/` run). `proofs.yml` and `check-all.sh` run it; all twelve chapter 11 cheats are refused.

## Engine owner resolution (2026-12-01, round 2)

Each engine request of this file, as answered by the engine owner. Deferred items carry the line estimate that owner ruling 0006 #24 requires; the engine measures 13,611 lines after this round (`AUDIT-LOG/engine.md`).

- **§2:** **Resolved** with the canonical open-12-06-requests §1: under `--reference` (and `check --all`) the learner's `ANSWERS.toml`/`VERDICTS.toml` is written from the protected file (each first answer; each verdict with an evidence command of its first accepted subcommand on its target) and graded against it, so lists and `lesson` keys are no longer read as the learner's (selftest rows 220, 221).

## Chapter applied: §2 restore (2026-12-01, fixer round 3)

- **Lists restored.** The protected `ANSWERS.toml` of `11-01-st`, `11-02-st`, `11-04-st` and `11-05-st` again hold the accepted-answer lists from their header comments, with `lesson = "11-0N"` on every table. `11-01-st` takes `["d", "(d)"]` and so on, as its header said. The header comments now say the lists are restored.
- **11-06-st.** It adds `lesson = "11-06"` and accepts `"head✝"` beside `"head"` for `still_dagger`.
- **READMEs.** The 02-st and 05-st READMEs drop "case counts", and with it "in lowercase" and "capital letter", which the lists now cover.
- **Verdicts.** `./prove check <ID> --reference` for each of the five → "goal met: every answer matches the protected answers". Starters → "starter state: no answer yet". On the scratch copy, `(d)`, `None`, `n = 5`, lowercase `c` and `head✝` were accepted, and a wrong `p4` printed "`p4`: `d` is not the answer … revisit 11-01" with the lesson link.

## Engine owner triage (Mastery pre-flight, 2026-12-08)

- §1 and §2 engine halves done (rows registered; answers under `--reference`). No engine item open.
