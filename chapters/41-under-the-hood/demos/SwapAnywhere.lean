-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# SwapAnywhere
Lesson 41-03's two-handed pair. `P` is any property at all, of propositions or of functions; the
proof knows nothing about it. To move a fact about `P` from one argument to another, the two
arguments must be equal, and here they are only equivalent (two propositions) or agree at every
input (two functions). Which axiom does each theorem use?
-/
namespace SwapAnywhere

/-- The restatement rule: equivalent propositions can be swapped inside any property. -/
theorem restate (P : Prop → Prop) (a b : Prop) (h : P (a ∧ b)) : P (b ∧ a) := by
  have e : (a ∧ b) = (b ∧ a) := by
    apply propext
    constructor
    · intro hab
      exact ⟨hab.2, hab.1⟩
    · intro hba
      exact ⟨hba.2, hba.1⟩
  rw [← e]
  exact h

/-- The refactor rule: two implementations that agree at every input can be swapped inside any
property. -/
theorem refactor (P : (Nat → Nat) → Prop) (h : P (fun n => 2 * n)) : P (fun n => n + n) := by
  have e : (fun n : Nat => 2 * n) = (fun n => n + n) := by
    funext n
    omega
  rw [← e]
  exact h

/-- info: 'SwapAnywhere.restate' depends on axioms: [propext] -/
#guard_msgs in
#print axioms restate

/-- info: 'SwapAnywhere.refactor' depends on axioms: [propext, Quot.sound] -/
#guard_msgs in
#print axioms refactor

end SwapAnywhere
