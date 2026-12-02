-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# WlogDefault
Lesson 34-03's `wlog` without a `generalizing` clause, on the statement of
`examples/OrderedCollision.lean`. Read the hypothesis `H` in the first goal after the `wlog` line:
which variables does it speak about for every value, and which arguments does the call to `H` need?
The file ends with the same statement proved by a `by_cases` split: how much longer is it?
-/
namespace WlogDefault

theorem ordered_collision (f : ℕ → ℕ) (x y : ℕ) (hne : x ≠ y) (h : f x = f y) :
    ∃ i j, i < j ∧ f i = f j := by
  wlog hxy : x < y with H -- @at w1
  · exact H f y x (Ne.symm hne) h.symm (by omega) -- @at w2
  · exact ⟨x, y, hxy, h⟩ -- @at w3

/-- The same statement, split on the order with `by_cases` instead. -/
theorem ordered_collision_cases (f : ℕ → ℕ) (x y : ℕ) (hne : x ≠ y) (h : f x = f y) :
    ∃ i j, i < j ∧ f i = f j := by
  by_cases hxy : x < y
  · exact ⟨x, y, hxy, h⟩
  · exact ⟨y, x, by omega, h.symm⟩

end WlogDefault
