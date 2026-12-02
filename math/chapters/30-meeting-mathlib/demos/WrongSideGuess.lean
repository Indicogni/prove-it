-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# WrongSideGuess
Lesson 30-02: a guess built from the convention. The hypothesis says `x ≤ y`; the goal adds `z`
on the left of both sides. The name `add_le_add_left` exists on this pin, with exactly this many
arguments. Does Lean accept it here?
-/
namespace WrongSideGuess

theorem add_on_the_left (x y z : ℝ) (h : x ≤ y) : z + x ≤ z + y := by
  exact add_le_add_left h z

end WrongSideGuess
