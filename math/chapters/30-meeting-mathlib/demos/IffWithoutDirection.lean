-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# IffWithoutDirection
Lesson 30-02: `max_le_iff` is the right lemma for this goal, and the hypothesis fits its left
side. The line hands `h` to the lemma directly. Does Lean accept it?
-/
namespace IffWithoutDirection

theorem both_at_most_one (x y : ℝ) (h : max x y ≤ 1) : x ≤ 1 ∧ y ≤ 1 := by
  exact max_le_iff h

-- The same line, with its message pinned in full.
/--
error: Function expected at
  max_le_iff
but this term has type
  max ?m.18 ?m.19 ≤ ?m.20 ↔ ?m.18 ≤ ?m.20 ∧ ?m.19 ≤ ?m.20

Note: Expected a function because this term is being applied to the argument
  h
-/
#guard_msgs in
example (x y : ℝ) (h : max x y ≤ 1) : x ≤ 1 ∧ y ≤ 1 := by
  exact max_le_iff h

end IffWithoutDirection
