-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Data.Set.Image
import Mathlib.Basic.Real.Basic
/-!
# BoundedBinders
Lessons 32-01 and 32-04: a binder with a condition. `∀ n ∈ s, P n` elaborates when `s` is a set,
and `∃ ε > 0, P ε` elaborates for a real `ε`. What does each one stand for? The option below makes
Lean print the long form instead of the short one.
-/
namespace BoundedBinders

variable (s : Set ℕ) (x : ℝ)

/-- info: ∀ (n : ℕ), n ∈ s → n + 0 = n : Prop -/
#guard_msgs in
set_option pp.mathlib.binderPredicates false in
#check ∀ n ∈ s, n + 0 = n

/-- info: ∃ ε, ε > 0 ∧ ε < x : Prop -/
#guard_msgs in
set_option pp.mathlib.binderPredicates false in
#check ∃ ε > 0, ε < x

/-- The short form and the long form are the same statement. -/
theorem forall_mem_is : (∀ n ∈ s, n + 0 = n) ↔ ∀ n, n ∈ s → n + 0 = n := Iff.rfl

/-- The same for `∃` with a condition: three parts, the witness, the condition and the claim. -/
theorem exists_pos_is : (∃ ε > 0, ε < x) ↔ ∃ ε, ε > 0 ∧ ε < x := Iff.rfl

end BoundedBinders
