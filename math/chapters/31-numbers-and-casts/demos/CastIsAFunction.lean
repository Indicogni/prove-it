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
# CastIsAFunction
Lesson 31-02: how Lean prints a sum that is cast, a cast that is summed, and a cast of a cast,
first with the arrow `↑` and then with the cast functions written out by name.
-/
namespace CastIsAFunction

/-- info: fun a b => ↑(a + b) : ℕ → ℕ → ℝ -/
#guard_msgs in
#check fun (a b : ℕ) => ((a + b : ℕ) : ℝ)

/-- info: fun a b => ↑a + ↑b : ℕ → ℕ → ℝ -/
#guard_msgs in
#check fun (a b : ℕ) => (a + b : ℝ)

/-- info: fun a b => Nat.cast (a + b) : ℕ → ℕ → ℝ -/
#guard_msgs in
set_option pp.coercions false in
set_option pp.fieldNotation false in
#check fun (a b : ℕ) => ((a + b : ℕ) : ℝ)

/-- info: fun a b => Nat.cast a + Nat.cast b : ℕ → ℕ → ℝ -/
#guard_msgs in
set_option pp.coercions false in
set_option pp.fieldNotation false in
#check fun (a b : ℕ) => (a + b : ℝ)

/-- info: fun k q => Int.cast k + Rat.cast q : ℤ → ℚ → ℝ -/
#guard_msgs in
set_option pp.coercions false in
set_option pp.fieldNotation false in
#check fun (k : ℤ) (q : ℚ) => (k : ℝ) + q

/-- info: fun n => ↑↑n : ℕ → ℝ -/
#guard_msgs in
#check fun (n : ℕ) => ((n : ℤ) : ℝ)

end CastIsAFunction
