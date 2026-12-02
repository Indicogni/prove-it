-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Basic.Real.Basic
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.Zify
import Mathlib.Tactic.Qify
import Mathlib.Tactic.Lift
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.GCongr
import Mathlib.Tactic.LinearCombination
import Mathlib.Tactic.NthRewrite

/-!
# RingNfShowsWhatIsLeft
Lesson 31-05: `ring_nf` on the "freshman's cube" `(a + b) ^ 3 = a ^ 3 + b ^ 3`.
-/
namespace RingNfShowsWhatIsLeft

theorem freshman_cube (a b : ℝ) : (a + b) ^ 3 = a ^ 3 + b ^ 3 := by
  ring_nf

end RingNfShowsWhatIsLeft
