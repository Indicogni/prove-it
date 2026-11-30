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

theorem dvd_chain (a b c d : Nat) (hab : a ∣ b) (hbc : b ∣ c) (hcd : c ∣ d) : a ∣ d := by
  have hac : a ∣ c := Nat.dvd_trans hab hbc
  exact Nat.dvd_trans hac hcd

theorem dvd_chain_suffices (a b c d : Nat) (hab : a ∣ b) (hbc : b ∣ c) (hcd : c ∣ d) :
    a ∣ d := by
  suffices hac : a ∣ c by
    exact Nat.dvd_trans hac hcd
  exact Nat.dvd_trans hab hbc

/--
info: theorem PrintProofs.dvd_chain : ∀ (a b c d : Nat), a ∣ b → b ∣ c → c ∣ d → a ∣ d :=
fun a b c d hab hbc hcd =>
  have hac := Nat.dvd_trans hab hbc;
  Nat.dvd_trans hac hcd
-/
#guard_msgs in
#print dvd_chain

/--
info: theorem PrintProofs.dvd_chain_suffices : ∀ (a b c d : Nat), a ∣ b → b ∣ c → c ∣ d → a ∣ d :=
fun a b c d hab hbc hcd =>
  have hac := Nat.dvd_trans hab hbc;
  Nat.dvd_trans hac hcd
-/
#guard_msgs in
#print dvd_chain_suffices

theorem dvd_chain_show (a b c d : Nat) (hab : a ∣ b) (hbc : b ∣ c) (hcd : c ∣ d) : a ∣ d := by
  have hac : a ∣ c := Nat.dvd_trans hab hbc
  show a ∣ d
  exact Nat.dvd_trans hac hcd

/--
info: theorem PrintProofs.dvd_chain_show : ∀ (a b c d : Nat), a ∣ b → b ∣ c → c ∣ d → a ∣ d :=
fun a b c d hab hbc hcd =>
  have hac := Nat.dvd_trans hab hbc;
  id (Nat.dvd_trans hac hcd)
-/
#guard_msgs in
#print dvd_chain_show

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

/-- info: 'PrintProofs.dvd_chain' depends on axioms: [propext] -/
#guard_msgs in
#print axioms dvd_chain

end PrintProofs
