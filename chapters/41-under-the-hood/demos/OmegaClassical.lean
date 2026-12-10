-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# OmegaClassical
Exercise 41-02-ex2m: the zero case of a strong-induction proof. The hypothesis `hm : m < 0` is
impossible, and the goal `P m` is not arithmetic. `omega` closes it either way. Which axioms does
each proof rest on, and what does `exfalso` change? And on `m < Nat.zero`, the form the recursor's
zero case prints, what closes the goal with no axiom at all?
-/
namespace OmegaClassical

theorem by_omega (P : Nat → Prop) (m : Nat) (hm : m < 0) : P m := by
  omega

theorem by_exfalso (P : Nat → Prop) (m : Nat) (hm : m < 0) : P m := by
  exfalso
  omega

theorem by_cases_zero (P : Nat → Prop) (m : Nat) (hm : m < Nat.zero) : P m := by
  cases hm

/-- info: 'OmegaClassical.by_omega' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms by_omega

/-- info: 'OmegaClassical.by_exfalso' depends on axioms: [propext, Quot.sound] -/
#guard_msgs in
#print axioms by_exfalso

/-- info: 'OmegaClassical.by_cases_zero' does not depend on any axioms -/
#guard_msgs in
#print axioms by_cases_zero

end OmegaClassical
