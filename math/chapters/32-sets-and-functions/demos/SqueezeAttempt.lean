-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Tactic.Common
import Mathlib.Tactic.Linarith
import Mathlib.Basic.Real.Basic
/-!
# SqueezeAttempt
The attempt for read-the-state item 32-04-st. A teammate proves that `y ≤ x` when `y ≤ x + ε` for
every positive `ε`. They turn the statement around with `contrapose! h`, give a witness with `use`,
and get stuck. Read the goal at each anchor. After which line could no tactic finish the proof?
-/
namespace SqueezeAttempt

theorem ge_of_forall (x y : ℝ) (h : ∀ ε > 0, y ≤ x + ε) : y ≤ x := by
  contrapose! h -- @at w1
  use y - x -- @at w2
  sorry -- @at w3

end SqueezeAttempt
