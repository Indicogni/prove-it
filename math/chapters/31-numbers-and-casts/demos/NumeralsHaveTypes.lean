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
# NumeralsHaveTypes
Lesson 31-01: the type Lean gives a numeral on its own, with an annotation, and next to a number
of another type; `pp.numericTypes` prints every numeral's type. The last command asks about a
numeral with a decimal point.
-/
namespace NumeralsHaveTypes

/-- info: 2 : ℕ -/
#guard_msgs in
#check 2

/-- info: 2 - 3 : ℕ -/
#guard_msgs in
#check 2 - 3

/-- info: 2 : ℝ -/
#guard_msgs in
#check (2 : ℝ)

/-- info: (2 : ℝ) + (1 / 3 : ℝ) : ℝ -/
#guard_msgs in
set_option pp.numericTypes true in
#check (2 : ℝ) + 1 / 3

/-- info: fun n x => x + ↑n : ℕ → ℝ → ℝ -/
#guard_msgs in
#check fun (n : ℕ) (x : ℝ) => x + n

/-- info: fun n x => ↑n + x : ℕ → ℝ → ℝ -/
#guard_msgs in
#check fun (n : ℕ) (x : ℝ) => n + x

/-- info: ((3 : Float) + (4 : Float)) / (2 : Float) = 3.5 : Prop -/
#guard_msgs in
set_option pp.numericTypes true in
#check (3 + 4) / 2 = 3.5

end NumeralsHaveTypes
