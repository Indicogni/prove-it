<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 0009 Integrator rulings of the Phase 5 fixes

Status: integrator ruling record (2026-12-09); the owner may amend either ruling in `0000-owner-rulings.md`.

Two questions the Phase 5 validation raised that the rules did not settle. Each ruling below is applied in the same change; the AUDIT-LOG entry "Phase 5 integrator fixes" in `AUDIT-LOG/site.md` lists the files.

## 1. On the math lens, the twin of a software-domain gate may come first (reading of AUTHORING §5.2)

**Evidence.** Lesson 00-05 says a lens decides "which examples come first". On the math lens, though, six spine gates (04, 07, 08, 10, 11, 12) and CP1's blank page have a software-domain primary, and their mathematical twin was described only as a retake "after at least one day" (§5.2, "On failure"). CP3-M already said the reverse for its own pair ("If you prefer code to mathematics you may take the twin first instead; `spec/` is then your retake", `math/checkpoints/CP3M-after-33/README.md`).

**Ruling.** §5.2 fixes the retake rule (a retake is the other item of the pair, after at least a day), not which item of the pair a learner meets first. A learner on the math lens may take the twin first; the primary is then the retake, under the same one-day rule. Mastery (§5.3) already counts a pass on "the primary or the twin". The sentence "On the math lens you may take the twin first; the primary is then your retake." is added to the READMEs of gates 04, 07, 08, 10, 11 and 12, to those chapters' pages (their README), and to CP1's README and its `spec/README.md`. The engine needs no change: `./prove check --gate NN --twin` grades the twin whenever it is run.

**Not done (optional, recorded for chapter 31's owner).** Reframing the exercise stories of 31-02, 31-04 and 31-05 in mathematical terms.

## 2. Closure lessons stand alone; the closure is not widened (`open-site-variant-routes.md`, request 2)

**Question.** On Mastery (mathematics) through Mathematics express, the closure inserts a spine lesson that a Mastery lesson `requires` (09-06 for 44-02, 11-06 for 42-01) without the lessons before it. Should the closure also bring the lessons a closure lesson's prose leans on, or should that prose stand alone?

**Ruling.** Closure-lesson prose must stand alone; the closure is not widened. Widening would pull most of chapters 09 and 11 into a path whose point is to skip them, and every widened lesson would bring its own back-references. Applied:

- 44-02 no longer requires 09-06. It required it only for the array literal `#[a, b]`; 44-02 now glosses it ("an array literal; `mkAppM` takes its arguments as one array") and `xs[i]!`, and the construct schedule introduces `#[…]` again at 44-02, and `Array.size` and `Array.toList` (rows of its API table) at 44-04, on `mastery-math` (`also_introduced_in` on the 09-06 row). 09-06 is no longer on that route, so its eleven route warnings are gone.
- 11-06 stays in the closure (42-01 requires it). Its RECALL card has a per-lane substitute (`11-05-a|08-04-a`), its RECALL sentence names 08-04 as the alternative, and its mention of 11-04 says the lemma is in the file, proved.
- The remaining back-references on that route (41-02 to 09-03, 42-04 to 09-06, 43-01 to 01-04, 45-03 to 09-04 and 26-03) gained a qualifier or an alternative and a short gloss of what the reader needs.
- `Nat.dvd_mul_left` (11-01) gets an `also_introduced_in` row at 10-01, with a `#check` card beside `Nat.dvd_mul_right`, on `math-express` and `mastery-math`, so 45-02-ex2m's reference is no longer refused on that route.
- With no warnings left, the site build no longer marks any route `soft`: a back-reference or RECALL card off any route of any path is an error.
