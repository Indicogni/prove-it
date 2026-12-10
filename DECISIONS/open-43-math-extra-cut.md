<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-43 Math-lens Stretch 43-03-ex3m cut (tier 1)

Status: resolved 2026-12-09 (restored) (see the last section). Before: A tier-1 cut under AUTHORING §16.3 item 7 (the math-lens Mastery extras in `math/chapters/4x-…`), recorded 2026-12-08 by the chapter 43 fixer, round 1.

## Evidence

`./prove check 43-03-ex3m` prints "no item, file or folder `43-03-ex3m`", and the folder path prints "nothing to check" (`open-43-engine-requests.md` §3); once §3 lands, §4 applies (`linarith`, `positivity` and `nlinarith` are introduced at 31-03 on the math paths only). Learner pages advertised the item (43-03 PRACTICE, the chapter README's Lessons paragraph) although its "Done when" line could not be met.

## What the chapter does now

43-03 PRACTICE and the chapter README no longer mention `43-03-ex3m`; the Stretch of 43-03 is `43-03-ex3` on both lenses. The item's files stay in place (`math/chapters/43-macros/exercises/03-ex3m-an-inequality-tactic/` and its mirror under `math/solutions/`), checked by hand in the math package by the 43-03 builder. Its four hints were removed from `chapters/43-macros/HINTS.md`; they are kept below for the restore.

## Restore step (when `open-43-engine-requests.md` §3 and §4 land)

1. `./prove check 43-03-ex3m` must print "starter state" and `--reference` "goal met: pass" on the math paths.
2. Put back in 43-03 PRACTICE, after the Stretch sentence: "On the Math lens the Stretch is `43-03-ex3m`, an inequality tactic over the real numbers, built from Mathlib's `linarith`, `positivity` and `nlinarith`."
3. Put back in the chapter README's Lessons paragraph: "43-03 adds a Stretch on each lens (the math one, `43-03-ex3m`, uses Mathlib and lives under `math/`)".
4. Restore the four `### 43-03-ex3m hint N` sections in `HINTS.md` from the text below, and run `./prove dev gen --check` and `node site/build.mjs`.

## The four hints, as they stood

### 43-03-ex3m hint 1
Three kinds of inequality over the real numbers, one tactic for all of them. Your tactic tries a tactic for each kind until one works.

### 43-03-ex3m hint 2
`syntax "ineq" : tactic`, then one `macro_rules` per kind: `linarith` for linear consequences of the hypotheses, `positivity` for expressions built to be positive or nonnegative, `nlinarith` for consequences that need products of the hypotheses. The order decides which runs first and whose error you see when all fail.

### 43-03-ex3m hint 3
Declare `nlinarith`'s rule first, then `positivity`'s, then `linarith`'s: `linarith`, the cheapest, is tried first, and the error you see when all fail is `nlinarith`'s, the most informative.

### 43-03-ex3m hint 4
The full solution is `math/solutions/chapters/43-macros/exercises/03-ex3m-an-inequality-tactic/IneqTactic.lean`.

## Engine owner resolution (Mastery fixes, 2026-12-09)

Restored. §3 and §4 of `open-43-engine-requests.md` landed: `./prove check 43-03-ex3m` prints the starter state and `--reference` "goal met: pass". Steps 2 to 4 applied: 43-03 PRACTICE names the Math-lens Stretch again, the chapter README's Lessons paragraph says "43-03 adds a Stretch on each lens …", and the four `### 43-03-ex3m hint N` sections are back in `HINTS.md`.
