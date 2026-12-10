<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-31 Construct rows the chapter needs: `^`, `↑`, and the cast and field lemmas

Status: §5 open (integrator: a 31-03 schedule row; engine owner: five registry entries), recorded 2026-12-09 by the content fixer; §1-§4: engine side triaged 2026-12-08, nothing engine-side open (verified) ("Engine owner triage (Mastery pre-flight, 2026-12-08)", below); earlier status: open (integrator: schedule rows; engine owner: registry demos). **§1 is BLOCKING for chapter 31's definition of done** (fixer round 1, 2026-12-02): without a `^` row the lessons cannot show learner-copyable proofs in the notation the statements use. Recorded 2026-12-01 by the chapter 31 lead.

## §1 `^` on the math paths (BLOCKING)

**Evidence.** A policy spike on a scratch copy of the course (`.prove-out/scratch/ch31/course`, deleted after the run) with a 31-04 warm-up whose reference writes `have h : 0 ≤ (a - b) ^ 2 := by positivity`: `./prove --root <copy> check 31-04-ex1 --reference` printed

```text
policy: `(a - b) ^ 2` is not part of the course yet, so it cannot be used here (construct `^`)
```

A statement that uses `^` outside the GAPs passes (the same spike's 31-03 item had `(a + b) ^ 2` in locked statements and was refused only for library names). This is `DECISIONS/open-engine-branches.md` §2.

**What the chapter does now.** Every chapter 31 brief tells builders to keep `^` out of learner regions and reference solutions: statements may use it; proofs use `sq_nonneg (a - b)` as a term, `nlinarith [sq_nonneg (a - b)]`, `ring`, `push_cast`, and `x * x` where a learner must write a square.

**Request.** A construct row for `^` (`«term_^_»`, read "to the power", typed `^`) on the math paths. If chapter 30 does not take it at 30-01, chapter 31 proposes it at 31-01, whose subject is the arithmetic of the four number systems.

**Fixer round 1, 2026-12-02 (why this is now blocking).** Verified: `generated/schedule.constructs.json` has no `^` row on any path, so check 12 refuses `^` in learner lines, while the lessons' statements and states are full of it. A calc chain whose links end at `a * a + b * b` does not close a goal stated with `a ^ 2 + b ^ 2` (not definitionally equal on ℝ), so a learner cannot always route around the refusal by writing products. Until the row lands, the chapter applies this workaround, to be removed when it does (restore table):

| File | Workaround now | Restore when the row lands |
|---|---|---|
| `examples/AmGmCalc.lean` | the calc version states `2 * a * b ≤ a * a + b * b`, links in `x * x` form, `have hsq := sq_nonneg (a - b)` with no ascription | statement and links back to `^ 2`; `have hsq : 0 ≤ (a - b) ^ 2 := sq_nonneg (a - b)` |
| `lessons/05-…md` | `:::lean` note "Why `a * a` and not `a ^ 2`" after the two-handed math block; the lab lead-in says the lab writes squares as products | delete the note and that sentence; restore the `^` chain in the two-handed block |
| `lessons/04-…md` | `:::lean` note after the `SquareOfLarger@h1` state | delete the note |
| `exercises/{04-ex1,04-ex2,mx,05-ex1,05-ex2,05-ex3}/README.md`, `HINTS.md` hint 2 of the same items | one-line warning "Statements may use `^`, but your own proof lines cannot write it yet …" | delete the warning |
| `lessons/05-…md` PRACTICE, Core line | "write them as `sq_nonneg (…)` terms or as `x * x`, not with `^`" | delete that clause |

## §2 `↑` on the math paths

**Evidence.** `generated/schedule.constructs.json` introduces `↑` at 21-03, on the software paths only. Chapter 31 is where the math paths meet `↑` as a subject (31-02 "Casts are functions"; misconception M53 is first placed there).

**What the chapter does now.** Learners never need to write `↑`: they write type ascriptions such as `((hi - lo : ℕ) : ℝ)`, a construct since 01-02, and read `↑` in goals. 31-02 gives `↑` its spoken reading ("cast") and its input (`\u`) in prose.

**Request.** Add 31-02 to the `↑` row for the paths `math`, `math-express` and `mastery-math` (an `also_introduced_in` entry), so that the "Notation so far" card shows it on those paths from 31-02.

## §3 Mathlib constants

**Evidence.** The same spike: `Nat.cast_sub` and `mul_self_nonneg` in a reference were refused ("is a real library name, but it is not introduced in the course yet"); with `search = true` in `check.toml` the same reference passed ("goal met: pass … tactics within the 31-04 policy").

**What the chapter does now.** Items whose reference names a Mathlib lemma set `search = true` (allowed from 30-03 on the math paths, §3.7 rule 6), and their README names the lemma family to look for. Lessons show a `#check` card for each lemma they teach from `demos/CastLemmas.lean` or `demos/JunkValues.lean`, and write the name as a code span, because `{{name …}}` resolves only for registered constants.

**Request.** Rows, so that later chapters may use these names without `search = true` and prose may write `{{name …}}`:

| Lesson | Constants |
|---|---|
| 31-02 | `Nat.cast_add`, `Nat.cast_mul`, `Nat.cast_sub`, `Nat.cast_div`, `Nat.cast_inj`, `Nat.cast_le`, `Nat.cast_lt`, `Int.cast_natCast` |
| 31-03 | `sq_nonneg` |
| 31-04 | `div_zero`, `div_self`, `div_mul_cancel₀`, `add_div`, `sub_ne_zero` |

Lesson builders may add a constant their lesson teaches in a dated note below; the integrator decides the final list.

**Fixer round 1, 2026-12-02 (`{{name}}` test, site request).** AUTHORING §16.2 asks for `{{name …}}` on library constants, and §3.7 rule 6 allows it in Mathlib-branch lessons that show a `#check` card in the same lesson. Tested: `{{name Nat.cast_add}}` in the 31-02 table (the lesson pins its `#check` card) makes `node site/build.mjs` report "unknown constant in {{name Nat.cast_add}}". The site resolves `{{name}}` only from registered schedule rows, so the two rules conflict until the rows of this section land. Request to the site owner: resolve `{{name X}}` in a math-branch lesson when the same lesson pins `#check X` (or accept it once the row exists). Until then the chapter writes Mathlib constants as code spans; restore: every constant with a card in 31-02, 31-04 and 31-05 (`Nat.cast_add`, `Nat.cast_mul`, `Nat.cast_sub`, `Nat.cast_div`, `Int.cast_natCast`, `Nat.cast_inj`, `Nat.cast_le`, `div_zero`, `div_self`, `div_mul_cancel₀`, `add_div`, `Real.sqrt_eq_zero'`, `Real.log_neg_eq_log`, `GroupWithZero.inv_zero`, `sub_ne_zero`, `mul_le_mul_of_nonneg_right`, `sq_nonneg`) at its first prose mention. 31-04 now has a `#check sub_ne_zero` card (`demos/JunkValues.lean`).

## §4 `part` for this branch chapter

`chapter.json` has `"part": ""` and the README has `part: ""`, the convention of `DECISIONS/open-20-requests.md` §4. No new request.

### Note from the 31-05 builder, 2026-12-02

Lesson 31-05 shows `#check` cards (in `demos/GcongrBuildsATerm.lean`) for `mul_le_mul_of_nonneg_right`, `pow_le_pow_left₀` and `sq_nonneg`, and its examples use `mul_comm` in `rw [mul_comm b c]` and `nth_rw 2 [mul_comm]` (`examples/GcongrShapes.lean`). The Stretch reference (`31-05-ex3`) names `div_le_div_iff₀`. Proposed rows at 31-05: `mul_le_mul_of_nonneg_right`, `pow_le_pow_left₀`, `div_le_div_iff₀` (and `mul_comm` if no earlier math row has it). Until then the prose writes them as code spans and the items that name them set `search = true`. Also: `ring_nf at h` appears only in `examples/TargetedAlgebra.lean` (ungraded); no exercise needs an at-location form of `ring_nf`.

## Site owner, 2026-12-02 (branch round): resolution

Site request of §3 landed: `{{name X}}` resolves in a Mathlib-branch lesson when a demo or example of the chapter pins `#check X` under `#guard_msgs` (see `open-30-requests.md` §4); names with a schedule row resolve from the registry as before.

## Integrator, branch fixes (2026-12-02)

§1 resolved: `^` (`«term_^_»`) now has a math-package row at 30-01 on `math`, `math-express` and `mastery-math` (`generated/schedule.constructs.json`, registry entry `pow-math` with its demo in `tools/registry/math/Constructs.lean`), so check 12 accepts it in learner lines from 30-01 on every math path; the core paths keep 23-00/23-01. Learner walk: `30-03-ex2` with `rw [add_comm (b ^ 2) (a ^ 2)]` passes ("tactics within the 30-03 policy"). §2: `↑` gets an `also_introduced_in` entry at 31-02 on `math`, `math-express` and `mastery-math` (the generated registry now honours `also_introduced_in`, `tools/Prove/Dev/Registry.lean` `rowsWithAlso`). §3: rows at 31-02 (the eight cast lemmas), 31-04 (`div_zero`, `div_self`, `div_mul_cancel₀`, `add_div`, `sub_ne_zero`), 31-05 (`mul_le_mul_of_nonneg_right`, `pow_le_pow_left₀`, `div_le_div_iff₀`); `sq_nonneg` and `mul_comm` at 30-02. Restore applied: the `^` warnings are gone from the 04/05 READMEs, HINTS hint 2s, the 04 fold and the 05 PRACTICE clause; the 05 fold now says either form works. Not applied: `examples/AmGmCalc.lean` keeps its product form (it is correct; switching it needs a facts regeneration and a lesson re-read by the chapter owner). Code spans of the registered names became `{{name …}}` at their first prose mention. Chapter applied.

## Engine owner triage (Mastery pre-flight, 2026-12-08)

- Engine part done: `^` has its math registry entry `pow-math` and a row at 30-01 on every math path. No engine item open.

## §5 The algebra and order vocabulary at 31-03 (content fixer, 2026-12-09; open: integrator, engine owner)

**Evidence.** Phase 5 walkers on the math paths (accepted finding, owner 31): at chapter 35 the grader refuses the facts a mathematician writes first, `add_zero` ("introduced in 35-04"), `one_pos` and `abs_lt` ("in 35-05") and `le_abs_self` (not introduced), in 35-02-ex1 and 35-03-ex1; the intended route is findable only through hints.

**What the chapter did.** Lesson 31-03 now teaches the ten names in a section "Names for the small steps": a table of what each says, a worked `abs_lt.mp` step for `linarith`, the pinned failure of `linarith` without it, and a `:::deeper` fold with the ten `#check` cards from `math/chapters/31-numbers-and-casts/demos/AlgebraVocabulary.lean` (passes `./prove check`). The front matter keeps `constructs: []`, because `scripts/ci/split-check.mjs` requires it to match `generated/schedule.constructs.json`, which a chapter fixer does not edit.

**Request 1 (integrator): a schedule row at 31-03**, package `math`, items `add_zero`, `zero_add`, `mul_zero`, `mul_one`, `one_mul`, `zero_lt_one`, `one_pos`, `sub_nonneg`, `abs_lt`, `le_abs_self`, text "the algebra and order vocabulary, each with a `#check` card in `demos/AlgebraVocabulary.lean`". `sub_nonneg` (30-02) is already on every math path before 31-03, and `one_mul` (33-05), `add_zero` (35-04), `one_pos` and `abs_lt` (35-05) have rows of their own; for those, either an `also_introduced_in` entry at 31-03 on `math`, `math-express` and `mastery-math`, or a move of the item to the new row (35-04 and 35-05 then drop it from their front matter, chapter 35's change).

**Request 2 (engine owner): registry entries** in `tools/registry/constructs.math.json` with demos in `tools/registry/math/Constructs.lean` for the five names that have none: `zero_add`, `mul_zero`, `mul_one`, `zero_lt_one`, `le_abs_self`. Note: on this pin `#check mul_zero` prints `MulZeroClass.mul_zero` (an exported structure field), so the entry's `constant` is `MulZeroClass.mul_zero` while learners write `mul_zero`.

**Restore when both land:** 31-03's front matter `constructs` and its `chapter.json` entry list the ten names; the table's code spans become `{{name …}}`; `AlgebraVocabulary.check.toml` drops its last two comment lines. Then rerun `./prove dev gen`, `node scripts/ci/split-check.mjs` and `./prove check 35-02-ex1 --reference` and `35-03-ex1 --reference`, one at a time.
