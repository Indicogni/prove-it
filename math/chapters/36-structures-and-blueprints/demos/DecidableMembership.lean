-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.GroupTheory.Coset.Card

/-!
# DecidableMembership
Lesson 36-04: the teammate's `Fintype.card` statement from `FintypeCardLagrange.lean`, with one
more assumption in square brackets: a procedure that decides, for each element, whether it lies
in `H`. Does instance search find a list of the subgroup's elements now? And how does the proof
reach Mathlib's `Nat.card` statement?
-/
namespace DecidableMembership

theorem lagrange {G : Type} [Group G] [Fintype G] (H : Subgroup G) [DecidablePred (· ∈ H)] :
    Fintype.card H ∣ Fintype.card G := by
  rw [← Nat.card_eq_fintype_card, ← Nat.card_eq_fintype_card]
  exact Subgroup.card_subgroup_dvd_card H

/-! ## Without the extra assumption

A finite type has a list of its elements in classical logic: `Fintype.ofFinite` chooses one.
Which of the two classes below is data, and which is only a fact? Why does Lean not choose a list
for `↥H` by itself? -/

/-- info: Finite.{u_3} (α : Sort u_3) : Prop -/
#guard_msgs (whitespace := lax) in
#check Finite

/-- info: Fintype.ofFinite : (α : Type u_1) → [Finite α] → Fintype α -/
#guard_msgs (whitespace := lax) in
#check @Fintype.ofFinite

/-- A subgroup of a finite group is finite: Lean finds the `Finite` instance by search. -/
example {G : Type} [Group G] [Finite G] (H : Subgroup G) : Finite H := inferInstance

open Classical in
/-- The teammate's statement, with classical logic opened for this one theorem: instance search
may now use a classical decision procedure for membership. -/
theorem lagrange_classical {G : Type} [Group G] [Fintype G] (H : Subgroup G) :
    Fintype.card H ∣ Fintype.card G := by
  rw [← Nat.card_eq_fintype_card, ← Nat.card_eq_fintype_card]
  exact Subgroup.card_subgroup_dvd_card H

end DecidableMembership
