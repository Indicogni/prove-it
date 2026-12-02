<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Gate 30 paper item: the square of a sum

This part is graded by you, against "30-gate paper rubric" in
`math/chapters/30-meeting-mathlib/HINTS.md`. Write your answers in your own `NOTES.md`
(`./prove notes 30`) or on paper, then open the rubric.

## 1. The claim, in prose

For real numbers `a` and `b`:

> (a + b)² ≤ 2(a² + b²).

Prove it in plain mathematical prose, without Lean. You may use the chapter's two-squares
inequality, 2ab ≤ a² + b², and the rules you already trust for real numbers: multiplying out a
square, and adding the same number to both sides of `≤`. Write the proof as a short chain from
(a + b)² to 2(a² + b²), one rule per link.

## 2. From the reals to natural numbers

The gate's goal `cast_sum_square_le` states the claim for natural numbers `m` and `n`, with its
left side computed in `ℕ` and then read as a real number: `(((m + n) ^ 2 : ℕ) : ℝ)`.

- Which step does a paper proof of the natural-number version never write down, and which two
  facts about the cast from `ℕ` to `ℝ` does it rest on?
- Try the paper proof of the two-squares inequality, "(a − b)² ≥ 0, so multiply it out", with
  natural numbers and natural-number subtraction: compute (m − n)² in `ℕ` for `m = 2` and
  `n = 5`, then compute m² − 2mn + n² in `ℕ` too, from left to right. Do the two agree? What does
  this tell you about the subtraction route in `ℕ`? Name two ways around it: one that changes
  where you prove the inequality, and one that changes which proof you use.

## 3. The general statement Mathlib proves

In two or three sentences: name the lemma your answer to `cast_sum_square_le` used, and state in
words what it proves and over which kinds of numbers. Then say what your `rw` changed in the goal,
and why `exact?` could not find that lemma before the `rw`: what did the search compare?
