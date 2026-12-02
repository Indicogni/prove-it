---
id: 30-gate
tier: gate
minutes: 40
lesson: 30-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

# Gate 30: eight lemmas to hunt

## Requirement

Mathlib already proves each of the eight statements in `LemmaHunt.lean`, under a name you have
not been told. Your job is to find each name and to close each goal with it. Four goals take one
`exact` followed by the lemma applied to what it needs, and the difference of squares takes one
step, `exact` or `rw`, whichever you prefer.

Three goals are written in a shape on which `exact?` finds nothing: a product in another order
(lesson 30-03), membership in a finite set (30-05) and a cast from `ℕ` to `ℝ` (30-05). On these,
`exact?` reports that it could not close the goal, although the fact is in Mathlib. Restate each
one with one `rw [...]` (its list may name more than one lemma), search again, then close it with
one `exact`.

A rewrite lemma can take its terms by name, as in `rw [mul_comm c a]`. The checker does not yet
accept `^` in a term you write inside a proof (a request is open), so a rewrite argument that
names a term cannot contain `^` yet: write `_` in its place, or leave the arguments out.

Use the whole search ladder of lesson 30-03 while you work: guess a name from the naming
convention and `#check` it (30-02), run `exact?` in the goal, ask Loogle, ask a natural-language
search engine. Then replace the search tactic with the line it found, or with a lemma you prefer.
The answer you leave in the file names a lemma; search tactics are refused there.

Any lemma that closes the goal is fine: several goals have more than one Mathlib lemma that fits.
Read the hypotheses' names and order before you apply a lemma: a lemma with the right conclusion
can still ask for its hypotheses in another order or another form (30-02, 30-05). Some old names
you may find in blog posts or older answers are unknown on this pin (30-03).

The statements are supplied; you write the proofs. No lesson names a lemma that closes one of
these goals; the cards of 30-01 and 30-05 name the lemmas that move a cast, unfold a membership or
turn `¬ a < b` into `b ≤ a`.

## Required interface

| File | Namespace | Name | Statement | Your answer |
|---|---|---|---|---|
| `LemmaHunt.lean` | `LemmaHunt` | `inverse_positive` | `(x : ℝ) (hx : 0 < x) : 0 < x⁻¹` | one `exact` |
| `LemmaHunt.lean` | `LemmaHunt` | `distance_symm` | `(x y : ℝ) : \|x - y\| = \|y - x\|` | one `exact` |
| `LemmaHunt.lean` | `LemmaHunt` | `divide_keeps_lt` | `(a b c : ℝ) (hab : a < b) (hc : 0 < c) : a / c < b / c` | one `exact` |
| `LemmaHunt.lean` | `LemmaHunt` | `lt_of_positive_gap` | `(a b : ℝ) (h : 0 < a - b) : b < a` | one `exact` |
| `LemmaHunt.lean` | `LemmaHunt` | `scale_keeps_le` | `(a b c : ℝ) (hbc : b ≤ c) (ha : 0 ≤ a) : a * b ≤ c * a` | one `rw`, then one `exact` |
| `LemmaHunt.lean` | `LemmaHunt` | `prime_not_below_two` | `(p : ℕ) (hp : p.Prime) : p ∉ Finset.range 2` | one `rw`, then one `exact` |
| `LemmaHunt.lean` | `LemmaHunt` | `cast_sum_square_le` | `(m n : ℕ) : (((m + n) ^ 2 : ℕ) : ℝ) ≤ 2 * ((m : ℝ) ^ 2 + (n : ℝ) ^ 2)` | one `rw`, then one `exact` |
| `LemmaHunt.lean` | `LemmaHunt` | `difference_of_squares` | `(a b : ℝ) : (a + b) * (a - b) = a ^ 2 - b ^ 2` | one `exact` or one `rw` |

Readings: `ℝ` is "R", the real numbers, and `ℕ` is "N", the natural numbers (30-01); `x⁻¹` is
"x inverse"; `|x|` is "the absolute value of x"; `^` is "to the power"; `p.Prime` is "p is
prime"; `∉` is "is not a member of"; `Finset.range 2` is the finite set of `0` and `1`; `(k : ℝ)`
is the natural number `k` read as a real number, printed `↑k` (30-05).

Tactic policy, in plain words: the first four answers and the last are exactly one tactic step,
`exact` and a term built from Mathlib lemmas and the hypotheses (`.mp`, `.mpr` and dot notation
such as `h.le` are part of the term), or, for the last, `rw [...]` if you prefer. The three
restated goals take a `rw [...]` and an `exact`; the check requires both. `exact?`, `apply?`, `rw?`, `show_term`,
`hint`, `simp` in every form, `omega`, `decide` and `grind` are refused in your answers.
Otherwise, the tactics of lesson 30-05 on every math path.

## What the grader checks

`./prove check --gate 30` grades the file. A pass means your proofs were checked by the kernel
against the locked statements, and in detail:

- The eight theorems are locked: each must exist with exactly the statement above, and every line
  outside the GAP regions stays as supplied.
- No `sorry` remains, and every proof uses only the standard axioms (`propext`,
  `Classical.choice`, `Quot.sound`).
- The five one-step answers are one tactic each, as listed; the three restated
  goals use both `rw` and `exact`; the refused tactics above appear nowhere in your answers.
  Library lemma names are allowed: finding them is the task.
- Hidden witnesses apply the five theorems that have hypotheses at numbers that make the
  hypotheses true (for example `x = 2`, and `p = 2`, the smallest prime), so none of them holds
  only because its hypotheses never can. Hidden checks use the other three at concrete numbers.
- In a gate, your regions may not declare an `axiom`, change an option with `set_option`, or
  define notation, macros or new syntax (`notation`, `macro`, `syntax`, `elab` and their
  relatives), and they may not add `instance` or `attribute` lines.

How much to trust a local pass: the statement lock, the axiom list, the check that the supplied
definitions are unchanged, and the second check of every proof by Lean's kernel in a fresh
process are hard to fake. The rules about which tactics you used are only as strong as your
honesty, because you can edit anything on your machine, the grader included. Checking a Lean file
runs code on your machine. The course plans a run inside a locked-down sandbox; until it exists,
no sandboxed verdict is in force (lesson 12-05).

## Explain it

In your `NOTES.md` (`./prove notes 30`), under "30-gate", write one line per goal: which rung of
the ladder found the lemma (a guess from the naming convention checked with `#check`, `exact?`,
Loogle, or a natural-language search), and one sentence on why that lemma fits the goal: which of
its hypotheses your hypotheses fill, and in what order. For the three restated goals, add what
your `rw` changed in the goal, and why the search could not match the goal before it.

The paper item for this gate is `PAPER.md`; its rubric is "30-gate paper rubric" in
`math/chapters/30-meeting-mathlib/HINTS.md`. If the gate fails, read which check and which theorem
the report names; for most checks it also names a lesson to revisit. Retake on the twin
(`./prove check --gate 30 --twin`) after at least a day.

Done when: `./prove check --gate 30` prints "goal met: pass".
