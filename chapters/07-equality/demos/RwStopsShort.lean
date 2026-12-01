-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# RwStopsShort
After rewriting, `rw` tries to close the goal with `rfl`. In the first theorem that attempt
succeeds. In the second, the goal left after the rewrite is `b + 0 = b`, which the tactic `rfl`
proves (lesson 07-01). Does `rw` close it?
-/
namespace RwStopsShort

theorem closes (a b : Nat) (h : a = b) : a = b := by
  rw [h] -- @at c1 -- @safe

theorem stops (a b : Nat) (h : a = b) : a + 0 = b := by
  rw [h] -- @at s1 -- @safe

end RwStopsShort
