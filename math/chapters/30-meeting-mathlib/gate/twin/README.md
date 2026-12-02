---
id: 30-gate-twin
tier: twin
minutes: 40
lesson: 30-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

# Gate 30 twin: eight more lemmas to hunt

## Requirement

Mathlib already proves each of the eight statements in `LemmaHuntTwin.lean`, under a name you
have not been told. Find each name and close each goal with it. Four goals take one `exact`
followed by the lemma applied to what it needs, and the absolute value of a product takes one
`rw` with the lemma.

Three goals are written in a shape on which `exact?` finds nothing: a product in another order
(lesson 30-03), membership in a finite set (30-05) and a cast from `ℕ` to `ℝ` (30-05). On these,
`exact?` reports that it could not close the goal, although the fact is in Mathlib. Restate each
one with one `rw [...]` (its list may name more than one lemma), search again, then close it with
one `exact`.

A rewrite lemma can take its terms by name, as in `rw [mul_comm a c]`. The checker does not yet
accept `^` in a term you write inside a proof (a request is open), so a rewrite argument that
names a term cannot contain `^` yet: write `_` in its place, or leave the arguments out.

Use the whole search ladder of lesson 30-03 while you work: guess a name from the naming
convention and `#check` it (30-02), run `exact?` in the goal, ask Loogle, ask a natural-language
search engine. Then replace the search tactic with the line it found, or with a lemma you prefer.
The answer you leave in the file names a lemma; search tactics are refused there.

Any lemma that closes the goal is fine. One goal here is an "if and only if": the lemma that
states it may take a hypothesis first and give back the whole iff. Read the hypotheses' names and
order before you apply a lemma (30-02, 30-05). Some old names you may find in blog posts or older
answers are unknown on this pin (30-03).

The statements are supplied; you write the proofs. No lesson names a lemma that closes one of
these goals; the cards of 30-05 name the lemmas that move a cast or unfold a membership.

## Required interface

| File | Namespace | Name | Statement | Your answer |
|---|---|---|---|---|
| `LemmaHuntTwin.lean` | `LemmaHuntTwin` | `quotient_positive` | `(a b : ℝ) (ha : 0 < a) (hb : 0 < b) : 0 < a / b` | one `exact` |
| `LemmaHuntTwin.lean` | `LemmaHuntTwin` | `triangle_with_square` | `(m : ℕ) (x : ℝ) : \|x + ((m ^ 2 : ℕ) : ℝ)\| ≤ \|x\| + \|(m : ℝ) ^ 2\|` | one `rw`, then one `exact` |
| `LemmaHuntTwin.lean` | `LemmaHuntTwin` | `lt_quotient_iff` | `(a b c : ℝ) (hc : 0 < c) : a < b / c ↔ a * c < b` | one `exact` |
| `LemmaHuntTwin.lean` | `LemmaHuntTwin` | `lt_of_negative_gap` | `(a b : ℝ) (h : a - b < 0) : a < b` | one `exact` |
| `LemmaHuntTwin.lean` | `LemmaHuntTwin` | `scale_swapped_keeps_le` | `(a b c : ℝ) (hbc : b ≤ c) (ha : 0 ≤ a) : b * a ≤ a * c` | one `rw`, then one `exact` |
| `LemmaHuntTwin.lean` | `LemmaHuntTwin` | `one_below_prime` | `(p : ℕ) (hp : p.Prime) : 1 ∈ Finset.range p` | one `rw`, then one `exact` |
| `LemmaHuntTwin.lean` | `LemmaHuntTwin` | `power_grows` | `(a : ℝ) (m n : ℕ) (ha : 1 < a) (hmn : m < n) : a ^ m < a ^ n` | one `exact` |
| `LemmaHuntTwin.lean` | `LemmaHuntTwin` | `abs_of_product` | `(a b : ℝ) : \|a * b\| = \|a\| * \|b\|` | one `rw` |

Readings: `ℝ` is "R", the real numbers, and `ℕ` is "N", the natural numbers (30-01); `|x|` is
"the absolute value of x"; `^` is "to the power"; `↔` is "if and only if"; `p.Prime` is "p is
prime"; `Finset.range p` is the finite set of the natural numbers below `p`; `(m : ℝ)` is the
natural number `m` read as a real number, printed `↑m`, and `((m ^ 2 : ℕ) : ℝ)` is the square
computed in `ℕ`, then read as a real number (30-05).

Tactic policy, in plain words: five answers are exactly one tactic step, `exact` and a term built
from Mathlib lemmas and the hypotheses (`.mp`, `.mpr` and dot notation such as `h.le` are part of
the term), or `rw [...]` for the last goal. The three restated goals take a `rw [...]` and an
`exact`; the check requires both. `exact?`, `apply?`, `rw?`, `show_term`, `hint`, `simp` in every
form, `omega`, `decide` and `grind` are refused in your answers. Otherwise, the tactics of lesson
30-05 on every math path.

## What the grader checks

`./prove check --gate 30 --twin` grades the file. A pass means your proofs were checked by the
kernel against the locked statements, and in detail:

- The eight theorems are locked: each must exist with exactly the statement above, and every line
  outside the GAP regions stays as supplied.
- No `sorry` remains, and every proof uses only the standard axioms (`propext`,
  `Classical.choice`, `Quot.sound`).
- The five one-step answers are one tactic each, `exact` or `rw` as listed; the three restated
  goals use both `rw` and `exact`; the refused tactics above appear nowhere in your answers.
  Library lemma names are allowed: finding them is the task.
- Hidden witnesses apply the six theorems that have hypotheses at numbers that make the
  hypotheses true (for example `a = 1` and `b = 2`, and `p = 2`, the smallest prime), so none of
  them holds only because its hypotheses never can. Hidden checks use the other two at concrete
  numbers.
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

In your `NOTES.md` (`./prove notes 30`), under "30-gate-twin", write one line per goal: which rung
of the ladder found the lemma (a guess from the naming convention checked with `#check`, `exact?`,
Loogle, or a natural-language search), and one sentence on why that lemma fits the goal. For the
three restated goals, add what your `rw` changed in the goal.

The paper item is `PAPER.md` in this folder; its rubric is "30-gate-twin paper rubric" in
`math/chapters/30-meeting-mathlib/HINTS.md`.

Done when: `./prove check --gate 30 --twin` prints "goal met: pass".
