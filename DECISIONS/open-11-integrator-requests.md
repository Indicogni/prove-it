<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-11 Chapter 11 integrator: what the chapter waits on, and restore notes

Status: open (engine owner: §1, §2; site owner: §3; global data owner: §4). Not blocking for the prose or the site build; §1 is blocking for `--reference` on the 15 items listed there. Recorded 2026-12-01 by the chapter 11 integrator.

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

## 4. Misconception tags tested outside their placements (global data owner, record only)

Three commits tag a misconception whose `site/misconceptions/M<n>.json` has no placement in that lesson: 11-04 commit (`misc=M7`, placed 03-03, 12-05, 41-03), 11-05 (`misc=M72`, placed 11-01), 11-06 (`misc=M44`, placed 10-01, 42-01). Each is a revisit by a distractor, which §4.9 allows; if the owner wants placements to list every revisit, add `{"lesson": "11-04", "note": "revisit"}` (and the 11-05, 11-06 rows) to the M files and the matching `chapter.json` entries in one change.

## 5. Fixer round 1 requests (engine owner, CI owner, chapter 10 owner)

- **CI does not read `cheats/`** (CI owner). `solutions/chapters/11-stuck/gate/cheats/C1`–`C6` and `gate/twin/cheats/C1`–`C6` are full learner files, each with a `WHAT.md` that states why it must fail. Nothing runs them. Request: a CI step that copies each `cheats/C<k>/<file>` over a scratch copy of the starter and asserts "goal not met" (with rows added, the reason in `WHAT.md`). Until then each cheat's walk command and verdict is recorded in `AUDIT-LOG/11.md`, fixer round 1.
- **"`omega` decides" in lesson 10-02** (chapter 10 owner, record only). Chapter 11 said "`omega` decides" linear arithmetic with `%` and `∣` by numerals; `demos/RemainderSplit.lean` pins a true claim of that shape that `omega` does not prove in one step (`3 ∣ n ∨ 3 ∣ n + 1 ∨ 3 ∣ 2 * n + 1`). Chapter 11's HINTS and the 06-ex2m `EXPLAIN.md` now say "usually proves". Lesson 10-02's wording about `omega`'s territory should be checked against the same demo; that is chapter 10's file, so this chapter does not edit it.
- **Misconception tags** (global data owner, replaces part of §4). Fixer round 1 retagged the 11-04 and 11-05 distractors that §4 listed with chapter-local tags (`sorry-voids-file`, `sorry-warning-count`, `bad-state-ignores-hypothesis`), so only the M44 note on 11-06 remains in §4's sense; commit b of 11-06 now carries `dagger-typed-as-dag`.
- **A generated message in a card** (site owner). §3.2 asks for at least one card per chapter from 04 on that shows a real Lean message next to an AI summary. Card `11-01-b` did, with the message typed by hand; the reviewers asked for no hand-typed message text, so it now refers to "omega's where-line naming a product". Cards render `q`/`a` with `renderInline`, and no fact field holds message text. Request: a fact field with the first error's text (for example `first_error_text`), or `{{output}}` in cards, so the card can quote the generated message again.
