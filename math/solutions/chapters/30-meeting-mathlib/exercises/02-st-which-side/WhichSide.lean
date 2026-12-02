-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# WhichSide
Read-the-state item 30-02-st. `demos/WrongSideGuess.lean` holds a teammate's one-line proof that
adding `z` on the left keeps `x ≤ y`; Lean refuses it. Here you write the line that works. The
statement is about real numbers only.
-/
namespace WhichSide

/-- `z` added on the left of both sides of `x ≤ y`. -/
theorem add_on_the_left (x y z : ℝ) (h : x ≤ y) : z + x ≤ z + y := by
  -- >>> GAP g1 (read-state): repair the teammate's line, in one `exact` line.
  exact add_le_add_right h z
  -- <<< GAP g1

/-- `add_on_the_left` applied to `0 ≤ 1`, with `0` added on the left. -/
theorem add_on_the_left_witness : (0 : ℝ) + 0 ≤ 0 + 1 :=
  add_on_the_left 0 1 0 zero_le_one

end WhichSide
