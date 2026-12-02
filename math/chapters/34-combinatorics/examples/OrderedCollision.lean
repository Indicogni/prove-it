-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# OrderedCollision
Lesson 34-03's `wlog` example. Pigeonhole hands you two different positions `x` and `y` with
`f x = f y`, in no particular order. Can you always name the smaller one first? The two cases
`x < y` and `y < x` are mirror images; `wlog` proves one and reduces the other to it. Before each
step, predict how many goals are open.
-/
namespace OrderedCollision

/-- A collision at two different positions gives a collision at an ordered pair `i < j`. -/
theorem ordered_collision (f : ℕ → ℕ) (x y : ℕ) (hne : x ≠ y) (h : f x = f y) :
    ∃ i j, i < j ∧ f i = f j := by
  wlog hxy : x < y generalizing x y with H -- @at w1
  · exact H y x (Ne.symm hne) h.symm (by omega) -- @at w2
  · exact ⟨x, y, hxy, h⟩ -- @at w3

end OrderedCollision
