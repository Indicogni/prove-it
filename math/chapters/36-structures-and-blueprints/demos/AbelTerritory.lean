-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Tactic.Abel

/-!
# AbelTerritory
Lesson 36-03: `abel` proves identities of sums and differences in an additive group where
`a + b = b + a`. It is asked for `a + b - a = b` twice: once where addition commutes
(`AddCommGroup`) and once where it need not (`AddGroup`). Which one does it close?
-/
namespace AbelTerritory

theorem cancel_first {A : Type} [AddCommGroup A] (a b : A) : a + b - a = b := by
  abel

/-- error: `abel_nf` made no progress on the goal -/
#guard_msgs in
example {A : Type} [AddGroup A] (a b : A) : a + b - a = b := by
  abel

end AbelTerritory
