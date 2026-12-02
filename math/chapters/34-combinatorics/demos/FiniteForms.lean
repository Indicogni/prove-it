-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# FiniteForms
Lesson 34-01's side notes: what a `Multiset` is, when two finite sets can be compared, and three
ways Mathlib says "finite", with two bridges between them. Read each type: what does it ask you
for, and what does it give back? The file proves nothing.
-/
namespace FiniteForms

/--
info: def Multiset.{u} : Type u → Type u :=
fun α => Quotient (List.isSetoid α)
-/
#guard_msgs in
#print Multiset

/-- info: @Finset.decidableEq : {α : Type u_1} → [DecidableEq α] → DecidableEq (Finset α) -/
#guard_msgs in
#check @Finset.decidableEq

/-- info: @Set.Finite.toFinset : {α : Type u_1} → {s : Set α} → s.Finite → Finset α -/
#guard_msgs in
#check @Set.Finite.toFinset

/-- info: @Set.ncard_coe_finset : ∀ {α : Type u_1} (s : Finset α), (↑s).ncard = s.card -/
#guard_msgs in
#check @Set.ncard_coe_finset

/-- info: Fintype.card.{u_3} (α : Type u_3) [Fintype α] : ℕ -/
#guard_msgs in
#check Fintype.card

end FiniteForms
