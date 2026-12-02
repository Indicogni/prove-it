-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# PrintProofs
Lesson 04-05. `#print` shows the term a proof built. The same statement is proved three ways (a
tactic script, a term, and a term with a tactic block inside); then a backward proof, a forward
proof with `have`, the same proof with `suffices`, the same proof with a `show` line, an `intro`
and an `assumption`. What does each one print?
Every output is pinned with `#guard_msgs`, at a width that fits both the editor and `./prove`.
-/
namespace PrintProofs

theorem pair_tactic (p q : Prop) (hp : p) (hq : q) : p ∧ q := by
  constructor
  · exact hp
  · exact hq

theorem pair_term (p q : Prop) (hp : p) (hq : q) : p ∧ q :=
  ⟨hp, hq⟩

theorem pair_mixed (p q : Prop) (hp : p) (hq : q) : p ∧ q :=
  ⟨hp, by exact hq⟩

/--
info: theorem PrintProofs.pair_tactic : ∀ (p q : Prop), p → q → p ∧ q :=
fun p q hp hq => ⟨hp, hq⟩
-/
#guard_msgs in
#print pair_tactic

/--
info: theorem PrintProofs.pair_term : ∀ (p q : Prop), p → q → p ∧ q :=
fun p q hp hq => ⟨hp, hq⟩
-/
#guard_msgs in
#print pair_term

/--
info: theorem PrintProofs.pair_mixed : ∀ (p q : Prop), p → q → p ∧ q :=
fun p q hp hq => ⟨hp, hq⟩
-/
#guard_msgs in
#print pair_mixed

theorem may_comment (member canView verified canComment : Prop) (viewRule : member → canView)
    (commentRule : canView → verified → canComment) (hMember : member) (hVerified : verified) :
    canComment := by
  apply commentRule
  · apply viewRule
    exact hMember
  · exact hVerified

/--
info: theorem PrintProofs.may_comment : ∀ (member canView verified canComment : Prop),
  (member → canView) → (canView → verified → canComment) → member → verified → canComment :=
fun member canView verified canComment viewRule commentRule hMember hVerified =>
  commentRule (viewRule hMember) hVerified
-/
#guard_msgs in
#print may_comment

theorem sum_bound (d a b : Nat) (hpos : 0 < a + b) (hda : d ∣ a) (hdb : d ∣ b) :
    d ∣ a + b ∧ d ≤ a + b := by
  have hsum : d ∣ a + b := Nat.dvd_add hda hdb
  exact ⟨hsum, Nat.le_of_dvd hpos hsum⟩

theorem sum_bound_suffices (d a b : Nat) (hpos : 0 < a + b) (hda : d ∣ a) (hdb : d ∣ b) :
    d ∣ a + b ∧ d ≤ a + b := by
  suffices hsum : d ∣ a + b by
    exact ⟨hsum, Nat.le_of_dvd hpos hsum⟩
  exact Nat.dvd_add hda hdb

/--
info: theorem PrintProofs.sum_bound : ∀ (d a b : Nat), 0 < a + b → d ∣ a → d ∣ b → d ∣ a + b ∧ d ≤ a + b :=
fun d a b hpos hda hdb =>
  have hsum := Nat.dvd_add hda hdb;
  ⟨hsum, Nat.le_of_dvd hpos hsum⟩
-/
#guard_msgs in
#print sum_bound

/--
info: theorem PrintProofs.sum_bound_suffices : ∀ (d a b : Nat), 0 < a + b → d ∣ a → d ∣ b → d ∣ a + b ∧ d ≤ a + b :=
fun d a b hpos hda hdb =>
  have hsum := Nat.dvd_add hda hdb;
  ⟨hsum, Nat.le_of_dvd hpos hsum⟩
-/
#guard_msgs in
#print sum_bound_suffices

theorem sum_bound_show (d a b : Nat) (hpos : 0 < a + b) (hda : d ∣ a) (hdb : d ∣ b) :
    d ∣ a + b ∧ d ≤ a + b := by
  have hsum : d ∣ a + b := Nat.dvd_add hda hdb
  show d ∣ a + b ∧ d ≤ a + b
  exact ⟨hsum, Nat.le_of_dvd hpos hsum⟩

/--
info: theorem PrintProofs.sum_bound_show : ∀ (d a b : Nat), 0 < a + b → d ∣ a → d ∣ b → d ∣ a + b ∧ d ≤ a + b :=
fun d a b hpos hda hdb =>
  have hsum := Nat.dvd_add hda hdb;
  id ⟨hsum, Nat.le_of_dvd hpos hsum⟩
-/
#guard_msgs in
#print sum_bound_show

theorem keep_first (p q : Prop) (hp : p) : q → p := by
  intro hq
  exact hp

/--
info: theorem PrintProofs.keep_first : ∀ (p q : Prop), p → q → p :=
fun p q hp hq => hp
-/
#guard_msgs in
#print keep_first

theorem keep_first_assumption (p q : Prop) (hp : p) : q → p := by
  intro hq
  assumption

/--
info: theorem PrintProofs.keep_first_assumption : ∀ (p q : Prop), p → q → p :=
fun p q hp hq => hp
-/
#guard_msgs in
#print keep_first_assumption

theorem pair_show (p q : Prop) (hp : p) (hq : q) : p ∧ q :=
  show p ∧ q from ⟨hp, hq⟩

/--
info: theorem PrintProofs.pair_show : ∀ (p q : Prop), p → q → p ∧ q :=
fun p q hp hq =>
  have this := ⟨hp, hq⟩;
  this
-/
#guard_msgs in
#print pair_show

/-- info: 'PrintProofs.pair_tactic' does not depend on any axioms -/
#guard_msgs in
#print axioms pair_tactic

/-- info: 'PrintProofs.sum_bound' depends on axioms: [propext] -/
#guard_msgs in
#print axioms sum_bound

end PrintProofs
