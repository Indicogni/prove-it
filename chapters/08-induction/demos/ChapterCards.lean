-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ChapterCards
The `#check` card of every library constant chapter 08 introduces (AUTHORING §3.7 rule 6), the
recursors `Nat.rec` and `Nat.recAux` for the `:::deeper` fold of lesson 08-01, and the axiom lists
that lesson's `:::from-math` and `:::not-proved` cite. Every output is pinned with
`#guard_msgs`, so lessons quote these blocks verbatim; the two long ones compare with
`whitespace := lax`, because the editor and `./prove` break long lines at different widths.
Sections follow the lesson that first shows each card.
-/
namespace ChapterCards

/-! ## 08-01 (`:::deeper`): the recursor behind `induction` on `Nat` -/

/--
info: @Nat.rec : {motive : Nat → Sort u_1} →
  motive Nat.zero → ((n : Nat) → motive n → motive n.succ) → (t : Nat) → motive t
-/
#guard_msgs (whitespace := lax) in
#check @Nat.rec

/--
info: @Nat.recAux : {motive : Nat → Sort u_1} →
  motive 0 → ((n : Nat) → motive n → motive (n + 1)) → (t : Nat) → motive t
-/
#guard_msgs (whitespace := lax) in
#check @Nat.recAux

/-- info: 'Nat.rec' does not depend on any axioms -/
#guard_msgs in
#print axioms Nat.rec

/-! ## 08-01 (`:::not-proved`): where `propext` and `Quot.sound` come from -/

/-- A linear fact closed by `omega` alone, with no induction and no rewriting. -/
theorem omega_alone (a b : Nat) (h : a = b + 1) : 2 * a = 2 * b + 2 := by
  omega

/-- info: 'ChapterCards.omega_alone' depends on axioms: [propext, Quot.sound] -/
#guard_msgs in
#print axioms omega_alone

/-! ## 08-02 (`sumTo_formula` and the Stretch): rewriting facts about `*` and `+` -/

/-- info: Nat.mul_add (n m k : Nat) : n * (m + k) = n * m + n * k -/
#guard_msgs in
#check Nat.mul_add

/-- info: Nat.add_mul (n m k : Nat) : (n + m) * k = n * k + m * k -/
#guard_msgs in
#check Nat.add_mul

/-- info: Nat.mul_comm (n m : Nat) : n * m = m * n -/
#guard_msgs in
#check Nat.mul_comm

/-- info: Nat.add_comm (n m : Nat) : n + m = m + n -/
#guard_msgs in
#check Nat.add_comm

/-! ## 08-05: strong induction on `Nat` -/

/--
info: Nat.strongRecOn.{u} {motive : Nat → Sort u} (n : Nat)
  (ind : (n : Nat) → ((m : Nat) → m < n → motive m) → motive n) : motive n
-/
#guard_msgs (whitespace := lax) in
#check Nat.strongRecOn

/-- info: 'Nat.strongRecOn' does not depend on any axioms -/
#guard_msgs in
#print axioms Nat.strongRecOn

/--
info: protected def Nat.strongRecOn.{u} : {motive : Nat → Sort u} →
  (n : Nat) → ((n : Nat) → ((m : Nat) → m < n → motive m) → motive n) → motive n :=
fun {motive} n ind => WellFoundedRelation.wf.fix ind n
-/
#guard_msgs (whitespace := lax) in
set_option pp.proofs true in
#print Nat.strongRecOn

end ChapterCards
