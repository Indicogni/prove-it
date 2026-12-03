-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib

/-!
# SumFormulasRing
The two sum formulas of lesson 08-02 (the chapter's opening claim and the Stretch), stated with
Mathlib's `∑` over `Finset.range` and proved by induction on `n`. Each step peels off the last
term with `Finset.sum_range_succ`, uses the induction hypothesis, and lets `ring` multiply out
what is left, the part that 08-02's `sumTo_formula` does with named facts in a `calc` chain. Live
link from 08-02's `:::from-math` fold; optional and ungraded. It says nothing about fixed-width
machine integers.
-/
namespace SumFormulasRing

/-- Twice the sum of `0` to `n` is `n * (n + 1)`, for every natural number `n`. -/
theorem gauss (n : ℕ) : 2 * (∑ i ∈ Finset.range (n + 1), i) = n * (n + 1) := by
  induction n with
  | zero => simp
  | succ k ih =>
    rw [Finset.sum_range_succ, mul_add, ih]
    ring

/-- The first `n` odd numbers add up to `n ^ 2`. -/
-- @gate-leak-ok reason=chapter 08's ungraded live link, written before Gate 34; Gate 34's law G1 is the same statement, met again in a later branch chapter (DECISIONS/open-34-gate-requests.md, integrator)
theorem odd_squares (n : ℕ) : ∑ i ∈ Finset.range n, (2 * i + 1) = n ^ 2 := by
  induction n with
  | zero => simp
  | succ k ih =>
    rw [Finset.sum_range_succ, ih]
    ring

end SumFormulasRing
