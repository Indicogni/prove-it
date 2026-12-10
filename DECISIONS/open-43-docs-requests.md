<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-43 Requests from the chapter 43 docs writer

Status: resolved 2026-12-08 by the chapter 43 integrator (see "Chapter applied"). Recorded 2026-12-08 by the chapter 43 docs writer (HINTS.md, CONCEPTS.md, README.md). Neither item is blocking.

## 1. A demo for "a `by` block inside a term does not make a rule fail"

**Evidence.** `chapters/43-macros/CONCEPTS.md` (43-03, Real mistakes) and `HINTS.md` (`43-03-ex2m hint 2`) say that a check written as a `by` block inside a term, in a `macro_rules` alternative, is reported as an error and does not make Lean try the next rule. A scratch file (not committed) confirmed it on the pin, `lake env lean`:

```lean
syntax "dc" : tactic
macro_rules
  | `(tactic| dc) => `(tactic| (rw [Nat.mul_comm]; exact Nat.dvd_mul_right _ _))
macro_rules
  | `(tactic| dc) => `(tactic| exact Nat.dvd_trans (by decide) (Nat.dvd_mul_right _ _))
theorem t1 (y : Nat) : 3 ∣ y * 3 := by dc   -- error at `by decide`; the older rule is never tried
```

With the check as a tactic step, `(apply Nat.dvd_trans _ (Nat.dvd_mul_right _ _); decide)`, the same goal falls back to the older rule and passes.

**What the chapter does now.** The sentence stays in CONCEPTS and the hint, with no message quoted, because no demo pins it.

**Request.** Add `chapters/43-macros/demos/ByInTermNoFallback.lean` (with `#guard_msgs` on the error and a `.check.toml` `expect`), so the claim is backed by generated output; CONCEPTS can then quote the message in a `text` fence.

## 2. `02-ex2` EXPLAIN.md gives the wrong level boundary

**Evidence.** `solutions/chapters/43-macros/exercises/02-ex2-the-test-implication/EXPLAIN.md` says "at a level above 35 the hidden checks with `&&` and `||` fail". A scratch check with `infixr:L " ==> " => implies`: at 29 both `a || b ==> c` and `a && b ==> c` read as written; at 30 the `||` check is a parse error (`unexpected token '==>'`); at 33 `decide` refutes it (`a || (b ==> c)`). So the hidden checks break from level 30 up, not only above 35.

**What the chapter does now.** `HINTS.md` (43-02 check your explanation) says "at a level of 30 or more", which matches the scratch run.

**Request.** The lesson owner changes "above 35" to "of 30 or more" in that EXPLAIN.md.

## Chapter applied (chapter 43 integrator, 2026-12-08)

- §1: `chapters/43-macros/demos/ByInTermNoFallback.lean` with `ByInTermNoFallback.check.toml` (`expect = "sorry by_in_term"`). `by_in_term` pins the error of the newest rule under `#guard_msgs` ("Expected type must not contain free variables", on `3 ∣ y`); the older rule, which closes the goal, is never tried. `tactic_step` makes the same check a tactic step and is proved by the fallback. `./prove check chapters/43-macros/demos/ByInTermNoFallback.lean` → "as expected: sorry by_in_term"; plain `lake env lean` prints nothing. `CONCEPTS.md` (43-03, Real mistakes) now cites the demo. No `text` fence was added.
- §2: `solutions/chapters/43-macros/exercises/02-ex2-the-test-implication/EXPLAIN.md` now says the `||` check fails from level 30 and the `&&` check above 35. Checked on a scratch copy with the construct rows: `infixr:29` passes; 30 gives a parse error in `looser_than_or`; 33 a `decide` refutation of `looser_than_or`; 36 refutations of `looser_than_and` and `looser_than_or`.

Status: both items resolved.
