-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Data.Int.Notation
import Mathlib.Tactic.NormNum

/-!
# RationalsEvaluateButDoNotDecide
Lesson 31-01, for a `:::deeper` fold: `1 / 2 + 1 / 2 = 1` over `ℚ`, checked once by `#guard`
and once by `decide`.
-/
namespace RationalsEvaluateButDoNotDecide

#guard (1 / 2 + 1 / 2 : ℚ) = 1

example : (1 / 2 + 1 / 2 : ℚ) = 1 := by decide

end RationalsEvaluateButDoNotDecide
