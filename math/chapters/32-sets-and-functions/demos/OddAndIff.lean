-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Data.Set.Image
import Mathlib.Algebra.Ring.Parity
/-!
# OddAndIff
Lesson 32-01: what `Odd` means, the library fact that links it to remainders, and the rule that
turns an `↔` around. Can the even-numbers equation be finished in one line once `ext` has run?
And which axioms do the two library facts of the lesson's lab rest on?
-/
namespace OddAndIff

/--
info: def Odd.{u_2} : {α : Type u_2} → [Semiring α] → α → Prop :=
fun {α} [Semiring α] a => ∃ k, a = 2 * k + 1
-/
#guard_msgs in
#print Odd

/-- info: @Nat.odd_iff : ∀ {n : ℕ}, Odd n ↔ n % 2 = 1 -/
#guard_msgs in
#check @Nat.odd_iff

/-- info: Iff.symm {a b : Prop} (h : a ↔ b) : b ↔ a -/
#guard_msgs in
#check Iff.symm

/-- The even numbers by remainder and by `Even`, in two lines. -/
theorem evens_by_symm : {n : ℕ | n % 2 = 0} = {n | Even n} := by
  ext n -- @at e1
  exact Nat.even_iff.symm -- @at e2

/-- info: 'Set.mem_ofPred_eq' does not depend on any axioms -/
#guard_msgs in
#print axioms Set.mem_ofPred_eq

/-- info: 'Nat.even_iff' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms Nat.even_iff

end OddAndIff
