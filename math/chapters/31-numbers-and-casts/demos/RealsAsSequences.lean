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
# RealsAsSequences
Lesson 31-01: `#eval` on a real numeral, on a sum and on a product of reals. What does Lean print
for a real number, and is it the number?
-/
namespace RealsAsSequences

/-- info: Real.ofCauchy (sorry /- 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, ... -/) -/
#guard_msgs in
#eval (2 : ℝ)

/-- info: Real.ofCauchy (sorry /- 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, ... -/) -/
#guard_msgs in
#eval (1 + 2 : ℝ)

/-- info: Real.ofCauchy (sorry /- 6, 6, 6, 6, 6, 6, 6, 6, 6, 6, ... -/) -/
#guard_msgs in
#eval (2 : ℝ) * 3

end RealsAsSequences
