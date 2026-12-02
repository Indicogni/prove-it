<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Checkpoint CP3-M, paper item: rubric

Grade yourself honestly; nobody else sees it. Each line is worth one point. **Pass line: 9 of 12, including the point of 1(b) and both points of 1(c).** Every claim below about what is true is checked in `PaperEvidence.lean`, next to this file.

## 1. The proof (6 points)

- **(a) The starting fact, 1 point.** Starts from a square that is at least 0, `(x - 1)² ≥ 0`, and says why it holds: a square of a real number is never negative. Any other square that leads to the claim earns the point; "by AM–GM" without the square earns nothing, because it names the result instead of proving it.
- **(b) Where `x > 0` is used, 1 point.** Names the place in the proof where the sign of `x` matters (dividing by `x`, or multiplying the claim by `x`) and that a negative `x` would reverse the inequality at that step. At `x = -1` the square fact gives `(-1)² + 1 ≥ 2 · (-1)`, which is true, while the claim gives `-1 + 1/(-1) = -2 ≥ 2`, which is false: the reversal is real.
- **(c) The algebra, 2 points.** One point for expanding the square, `x² - 2x + 1 ≥ 0`, so `x² + 1 ≥ 2x`. One point for the division: dividing by `x > 0` gives `x + 1/x ≥ 2`. The route through the identity `x + 1/x - 2 = (x - 1)²/x` earns both points if it says why the identity holds (put everything over the denominator `x`, which is not 0) and why the right side is at least 0 (a square divided by a positive number).
- **(d) The conclusion, 1 point.** States that the claim holds for every `x > 0`, not only for the values tried.
- **(e) Equality, 1 point.** Equality holds exactly at `x = 1`: the proof turns into equalities only when `(x - 1)² = 0`.

A model proof. *Let `x` be a real number with `x > 0`. The square `(x - 1)²` is at least 0, since no real square is negative. Expanding it, `x² - 2x + 1 ≥ 0`, so `x² + 1 ≥ 2x`. Now divide both sides by `x`. Because `x` is positive, dividing by it keeps the direction of the inequality; for a negative `x` it would reverse it, and the claim indeed fails at `x = -1`, where the left side is `-2`. Dividing gives `x + 1/x ≥ 2`, since `x²/x = x` and `1/x` is the reciprocal; both use `x ≠ 0`, which `x > 0` gives. This holds for every positive `x`. Every step is an equivalence or keeps equality when `(x - 1)² = 0`, so the two sides are equal exactly when `x = 1`, where `1 + 1/1 = 2`.*

## 2. What the statement does not say (6 points)

- **2.1, 2 points.** One point for a negative `x`, such as `x = -1`: `-1 + 1/(-1) = -2`, and `-2 ≥ 2` is false, on paper and in Lean. One point for `x = 0`: in Lean `1 / 0` is 0, a junk value, so the left side is `0 + 0 = 0`, and `0 ≥ 2` is false; on paper `1/0` has no value at all, so this counterexample exists only in Lean (lesson 31-04).
- **2.2, 2 points.** One point for "true": at `x = 1` the left side is `1 + 1 = 2`; from `x = 2` on, `1 / x` is 0 on ℕ (division rounds down), and `x + 0 ≥ 2`. One point for "it is not a proof of the real inequality, and says nothing about it": on ℕ the reciprocal is almost always 0, so the statement holds because `x` itself is at least 2, not because of anything about reciprocals; the square argument of part 1 is not needed and does not apply (lessons 31-01, 12-03). Without `1 ≤ x` it would fail at `x = 0`, through `1 / 0 = 0`.
- **2.3, 2 points.** One point for the hypothesis: the step needs `x ≠ 0` (division by `x`, or simplifying `x²/x` to `x`), which follows from `x > 0` but must be said, and which `field_simp` asks for in that form (lesson 31-04). One point for `x = 0`: both sides of the identity are computed with junk values, the left side is `0 + 0 - 2 = -2` and the right side is `1/0 = 0`, so the identity is false there; a proof that never mentions `x ≠ 0` has a gap exactly at that point.

Revisit, by part: 1, lessons 31-03 and 31-05 (the algebra toolbox, inequalities); 2.1 and 2.3, 31-04 (junk values in fields); 2.2, 31-01 and 12-03 (`/` on the natural numbers).
