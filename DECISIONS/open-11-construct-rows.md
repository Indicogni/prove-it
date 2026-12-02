<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-11 Construct rows chapter 11 needs

Status: resolved; chapter applied 2026-12-01 (fixer round 3, "Chapter applied", below). Engine requests resolved 2026-12-01 by the engine owner ("Engine owner resolution", below; deferred items carry a line estimate); integrator requests resolved 2026-12-01 by the integrator ("Integrator resolution", below); open, **blocking for §16.2** (integrator: schedule rows in `generated/schedule.constructs.json` and the matching `constructs` lists in the chapters' `chapter.json` files, in one change; engine owner: registry demo regions in `tools/registry/core/Constructs.lean`). The chapter cannot fix this itself: it must not edit `generated/schedule.constructs.json`. `./prove check chapters/11-stuck --reference` must report 0 not met; it reports "0 in starter state, 46 passed, 30 as expected, 15 not met" (fixer round 2, 2026-12-01). Chapter 11 is not done until the rows of the first section land. Recorded 2026-12-01 by the chapter 11 lead; updated by the fixer, rounds 1 and 2.

## The request, complete (fixer round 2)

### Rows to add

| Row (syntax kind or constant) | Schedule at | Note |
|---|---|---|
| `+` (`«term_+_»`) | 01-02, and the fast lane 01-00 | as `open-01-construct-rows.md` asks |
| `*` (`«term_*_»`) | 01-02 and 01-00 | |
| `%` (`«term_%_»`) | 01-02 and 01-00 | |
| `<` (`«term_<_»`) | 01-02 and 01-00 | |
| `≤` (`«term_≤_»`) | 01-02 and 01-00 | |
| `α × β` (`«term_×_»`, the product type `Nat × Nat`) | 01-02 and 01-00 (or any lesson before 11-01 on every path) | the gate's `spaceSpec` and the twin's spec |
| `rfl` | 01-02 and 01-00 | requested by other chapters; chapter 11 passes without it (scratch run below) |
| `Nat.zero`, `Nat.succ` | 08-01 | from `induction n with \| zero … \| succ …` |
| `List.nil`, `List.cons` | 08-01 | from `induction xs with \| nil … \| cons …` |
| `ite_eq_left`, `ite_eq_right` | 11-01 | optional: the chapter works around them with `search = true` (restore table below) |

### Items refused today (15)

Every one is check 12 refusing one of the rows above, and nothing else: `11-01-ex1`, `11-01-ex2`, `11-01-ex2m`, `11-02-ex2`, `11-04-ex1`, `11-04-ex2`, `11-04-ex2m`, `11-05-ex3`, `11-06-ex2`, `11-06-ex2m`, `11-mx`, `11-review`, `11-ai1`, `11-gate`, `11-gate-twin`. For example `11-review` is refused on `tokens + amount` (`«term_+_»`), and the twin on `cost + reserve ≤ remaining` (`«term_≤_»`) and `Nat × Nat` (`«term_×_»`).

### Evidence that the rows are enough

Scratch copy `.prove-out/scratch/11-fix2/course` (rsync of the repository; deleted after the run), with entries added by hand to the copy's `generated/constructs.core.json` (`--root` reads the registry from the copy's generated file): the six syntax kinds and `rfl` at 01-02 and 01-00, and `Nat.zero`, `Nat.succ`, `List.nil`, `List.cons` at 08-01. `./prove --root <copy> check <copy>/chapters/11-stuck --reference` → "0 in starter state, 61 passed, 30 as expected, 0 not met". The same run without `rfl` → the same line. Starters on the copy: "32 in starter state, 29 passed, 30 as expected, 0 not met". This is evidence that nothing else is wrong, not a pass.

### Restore step, once the rows land

1. Rerun `./prove check chapters/11-stuck --reference` until it reports 0 not met.
2. If the 11-01 `ite_eq_left`/`ite_eq_right` row lands too, remove the `search = true` workarounds of the restore table below (11-01-ex1, 11-01-ex2, 11-02-ex2, the review) and rerun `--reference`; write `{{name ite_eq_left}}` and the other constants in the lessons' prose.
3. Append "Chapter applied" here, and a line to `AUDIT-LOG/11.md`.

## Evidence

The chapter's worked proofs, all checked (`./prove check chapters/11-stuck`: "0 in starter state, 20 passed, 17 as expected, 0 not met"), use these library constants, none of which `generated/constructs.core.json` registers today:

| Constant | Where the chapter uses it | `#check` card |
|---|---|---|
| `ite_eq_left`, `ite_eq_right` | every `if` proof: `by_cases hc : …` then `rw [f, ite_eq_left hc]` (`demos/FourStuck`, `demos/RefundStuck`, `examples/RefundFixed`, `examples/RefundAll`) and `simp only [step, ite_eq_left h]` (`demos/TrackerStuck`, `examples/TrackerStrong`) | `demos/CheckCards` |
| `Nat.dvd_mul_right`, `Nat.dvd_mul_left` | `examples/EvenProduct` (with `Nat.dvd_trans`, 03-04) | `demos/CheckCards` |
| `Nat.mod_lt`, `List.length_append`, `Nat.dvd_add`, `Nat.dvd_mul_right_of_dvd`, `Nat.dvd_mul_left_of_dvd` | `demos/SearchTactics`, `demos/SearchFails`, `examples/SixDvd`, `demos/SixDvdHalf` | `demos/CheckCards` |
| `Nat.add_mul`, `Nat.mul_add` | `examples/SumOddSquare` (`rw [ih, Nat.add_mul, Nat.mul_add]`) | 08's Stretch cards, per CURRICULUM 08 |

Why `ite_eq_left`: the chapter's Essentials lessons cannot use `split` (09-01 is not on the Essentials path). On this pin `if_pos` and `if_neg` are deprecated ("`if_pos` has been deprecated: Use `ite_eq_left` instead", checked in a scratch file), so the course may not ship them (§12.6); `simp only [h]` alone leaves `if True then …` (no `ite_true` in the set). `rw [f, ite_eq_left hc]` gives clean states (`demos/FourStuck` anchors `a2` to `a5`).

## What the chapter does now

Demos and examples use the constants freely. Lesson builders write `{{name …}}` only after the rows land, and until then name the constants in code spans. Exercises that need them set `search = true` from 11-03 on (§3.7 rule 6), or wait for the rows; 11-01 and 11-02 items are listed as blocked on this file in their AUDIT-LOG entries.

## Request

Add these rows (core package):

| Lesson | Items | Text |
|---|---|---|
| 11-01 | `ite_eq_left`, `ite_eq_right`, `Nat.dvd_mul_left` (and `Nat.dvd_mul_right` unless the 10-01 proposal below lands) | "`ite_eq_left` and `ite_eq_right` (an `if` equals its first branch when the condition holds, its second when it fails), `Nat.dvd_mul_left`, each with a `#check` card" |
| 11-03 | `List.length_append`, `Nat.dvd_add`, `Nat.dvd_mul_right_of_dvd`, `Nat.dvd_mul_left_of_dvd`, and `Nat.mod_lt` (on every path if the 09-03 proposal below does not land; otherwise on `math-express` only, which skips chapter 09) | "the library facts the search ladder finds, each with a `#check` card" |
| 11-03, paths `math-express` only | `ite_eq_left`, `ite_eq_right`, `Nat.dvd_mul_right`, `Nat.dvd_mul_left` | only if a math-express path through 11-03 needs them; the 11-03 brief avoids them, so this row should not be needed |
| 11-05 | `Nat.add_mul`, `Nat.mul_add` | only if chapter 08 does not register them on every core path |

Proposals from neighbouring chapters, as of 2026-12-01 (their `chapter.json` files): 10-01 lists `Nat.dvd_mul_right` (10-01 is on every path through 11-01 and 11-03, so 11-01 then needs no row for it); 09-03 lists `Nat.mod_lt` (chapter 09 is not on the `math-express` path, so 11-03 still needs a `math-express` row for it); 09-03 also lists the tactic `split`, which would make `split` available to 11-01 and 11-02 on the Essentials path. Chapter 11's worked proofs do not depend on either outcome: they use `by_cases` and `ite_eq_left`.

Also check two syntax kinds the 11-05 and 11-06 items need on a scratch spike: the structure update `{ s with f := … }` (02-01 registers `{ x := … }`; the `with` clause may be a separate kind) and `set_option … in` inside a tactic block (01-04 registers `set_option`). `%` is requested by `DECISIONS/open-01-construct-rows.md`.

## Syntax rows and constructor rows (fixer round 1, **blocking**)

The library constants above are only part of it. `./prove check chapters/11-stuck --reference`, fixer round 1, 2026-12-01: "0 in starter state, 43 passed, 26 as expected, 15 not met". Every not-met line is check 12 refusing a token or constant with no row on the path. The rows the chapter's references need, by token:

| Row | Lesson to schedule it at | Items refused today | Also requested in |
|---|---|---|---|
| `«term_+_»` | 01-02 (or 03-xx) | 11-01-ex2m, 11-02-ex2, 11-04-ex1, 11-04-ex2m, 11-05-ex3, 11-mx, 11-review, 11-ai1, gate twin | `open-01-construct-rows.md`, `open-03-plus-construct.md` |
| `«term_<_»` | 01-02 | gate (`cars < capacity`) | `open-03-plus-construct.md` |
| `«term_≤_»` | 01-02 | 11-01-ex1, 11-01-ex2, 11-04-ex2, 11-06-ex2, gate | `open-01-construct-rows.md` |
| `«term_*_»` | 01-02 | 11-01-ex1, 11-04-ex2m, gate twin | new here |
| `«term_%_»` | 01-02 | 11-06-ex2m | `open-01-construct-rows.md` |
| `«term_×_»` (the product type `Nat × Nat`) | 06-xx or 12-04 | gate, twin (`spaceSpec`, the twin's spec), every mutation item whose input is a pair | new here; 12-04-ex2 needs it too |
| `Nat.zero`, `Nat.succ` (from `induction n with \| zero … \| succ …`) | 08-01 | 11-01-ex2m, 11-ai1 | `open-08-04-restore.md`, `open-10-gate-builder.md` §1 |
| `List.nil`, `List.cons` (from `induction xs with \| nil … \| cons …`) | 08-01 | 11-mx | `open-10-gate-builder.md` §1 |
| `ite_eq_left`, `ite_eq_right` | 11-01 (table above) | 11-01-ex1, 11-01-ex2, 11-02-ex2, 11-review (worked around, below) | this file |

### Chapter workaround and restore table

The chapter cannot write around the syntax rows: every item above states or proves something with `+`, `≤` or `*`. For `ite_eq_left`/`ite_eq_right`, round 1 sets `search = true` on the items that use them before 11-03, so that once the arithmetic rows land the taught `rw [f, ite_eq_left hc]` is not refused. `search = true` before 11-03 departs from §3.7 rule 6 (allowed from 11-03 on); it is a temporary workaround, not a design.

| File | Workaround | Restore when |
|---|---|---|
| `chapters/11-stuck/exercises/01-ex1-fix-the-backoff/check.toml` | `search = true` | the 11-01 `ite_eq_left`/`ite_eq_right` row lands: delete the line, rerun `--reference` |
| `chapters/11-stuck/exercises/01-ex2-spend-the-whole-balance/check.toml` | `search = true` | the same |
| `chapters/11-stuck/exercises/02-ex2-prove-or-refute-the-refund/check.toml` | `search = true` | the same |
| `chapters/11-stuck/review/check.toml` | `search = true` (review is graded at 11-06, where search is allowed; kept only until the row lands, so that the review does not depend on it) | the same |
| `chapters/11-stuck/ai/1-maxheartbeats/check.toml` | `banned = "default"` (`open-11-gate-requests.md` §3) | §3 lands: restore `banned = "gate"` |
| lessons 11-01 to 11-05 prose | constants as code spans, not `{{name …}}` | the rows land: write `{{name ite_eq_left}}` and the others |

After the rows land, run `./prove check chapters/11-stuck --reference`; it must print "0 not met", and only then is chapter 11 done (§16.2). Append "Chapter applied" here.

## Integrator resolution (2026-12-01)

**Resolved.** Syntax rows: `+`, `*` at 01-01; `%`, `<`, `≤` at 01-02; term `rfl` at 01-05; `α × β` at 02-01 (the first lesson on every path before 11-01 that names the product type; it does not count toward the cap, like `Option`); `Nat.zero`, `Nat.succ`, `List.nil`, `List.cons` at 02-02, which comes before 08-01 on every path. Constants: 11-01 `ite_eq_left`, `ite_eq_right`, `Nat.dvd_mul_left`; 11-03 `Nat.dvd_mul_right_of_dvd`, `Nat.dvd_mul_left_of_dvd`, `Nat.mod_lt` (math-express skips 09-03; the row is on every path because 11-03 shows the card to every reader); 11-04 `Nat.mul_dvd_mul`. `List.length_append` (07-05), `Nat.dvd_add` (04-03), `Nat.dvd_mul_right` (10-01) and `Nat.add_mul`, `Nat.mul_add` (07-02, 07-05) are introduced earlier on every path through 11-0x, so 11-03 and 11-05 need no rows for them. The engine registered every constant.

Verified on the real tree: `./prove check chapters/11-stuck --reference` reports 0 not met; `--gate 11` and its twin pass. The chapter may remove the `search = true` workarounds of its restore table and write `{{name …}}`.

## Engine owner resolution (2026-12-01, round 2)

Each engine request of this file, as answered by the engine owner. Deferred items carry the line estimate that owner ruling 0006 #24 requires; the engine measures 13,611 lines after this round (`AUDIT-LOG/engine.md`).

- **Rows (registry):** **Resolved (engine half).** Registered with `#check` demo regions: `ite_eq_left`, `ite_eq_right`, `Nat.dvd_mul_left`, `Nat.dvd_mul_right`, `Nat.dvd_add`, `Nat.dvd_mul_right_of_dvd`, `Nat.dvd_mul_left_of_dvd`, `Nat.mod_lt`, `List.length_append`, `Nat.add_mul`, `Nat.mul_add`; `α × β`, `List.nil`, `List.cons`, `Nat.zero` and `Nat.succ` were registered and now have rows.

## Chapter applied (2026-12-01, fixer round 3)

Restore step done.

1. `./prove check chapters/11-stuck --reference` → "0 in starter state, 61 passed, 30 as expected, 0 not met". Starters: "32 in starter state, 29 passed, 30 as expected, 0 not met". `--gate 11` and `--gate 11 --twin` with `--reference`: "goal met" on the Lean file and on `ANSWERS.toml`.
2. `search = true` removed from the four items of the restore table (`11-01-ex1`, `11-01-ex2`, `11-02-ex2`, `11-review`), and also from the six other items whose comment named a missing row (`11-04-ex1`, `11-04-ex2`, `11-04-ex2m`, `11-05-ex2`, `11-05-ex2m`, `11-05-ex3`). Each `--reference` run reports "tactics within the 11-0N policy". Each `check.toml` comment now names the row it relies on.
   - **Kept.** The gate and the twin keep `search = true`, which §3.7 rule 6 allows at 11-03. Their `ite_eq_left`/`ite_eq_right` are 11-01 rows, and math-express reaches 11-03 without 11-01. Without the line, the gate reference failed with 5 findings: "`ite_eq_left` is not available yet at lesson 11-03; it is introduced later". `11-03-st` keeps it for the same reason, with `Nat.dvd_mul_left`, also an 11-01 row. `11-03-ex1`, `11-03-ex2` and `11-03-ex2m` keep it by design: finding a lemma with no row (`List.length_reverse`, `Nat.mod_le`, `Nat.dvd_sub`, `Nat.dvd_add_right`) is the exercise.
3. `{{name …}}` in the prose:
   - 11-01: `ite_eq_left`, `ite_eq_right`, `Nat.dvd_trans`.
   - 11-03: `Nat.mul_add`, `List.length_append` (twice), `Nat.dvd_add`, `Nat.dvd_mul_right_of_dvd`, `Nat.mod_lt` (twice), `Nat.dvd_trans`.
   - 11-04: `Nat.dvd_mul_left_of_dvd`.
   - Left as code spans: applications such as `ite_eq_left hc` and `Nat.dvd_mul_right a b`, which are terms rather than names; mentions of a constant before its row (the 11-01 table's `Nat.dvd_mul_right_of_dvd`, lesson 11-03); and `Nat.dvd_mul_left` in 11-03, which is not introduced on math-express.
   - `node site/build.mjs`: no `{{name}}` warning; each renders as a reference link.
