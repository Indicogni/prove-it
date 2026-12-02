-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# LibraryCards
The `#check` cards for the library facts chapter 04 uses (AUTHORING §3.7 rule 6). `Nat.dvd_refl` and
`Nat.dvd_trans` were introduced in lesson 03-04; this file repeats their cards for reference.
`Nat.le_of_dvd` is new in lesson 04-01, `Nat.pos_of_dvd_of_pos` in 04-02, and `Nat.dvd_add` and
`Nat.dvd_antisymm` in 04-03. The last commands list the axioms two of them rest on. Each output is
pinned with `#guard_msgs`.
-/
namespace LibraryCards

/-- info: Nat.dvd_refl (a : Nat) : a ∣ a -/
#guard_msgs in
#check Nat.dvd_refl

/-- info: Nat.dvd_trans {a b c : Nat} (h₁ : a ∣ b) (h₂ : b ∣ c) : a ∣ c -/
#guard_msgs in
#check Nat.dvd_trans

/-- info: Nat.le_of_dvd {m n : Nat} (h : 0 < n) : m ∣ n → m ≤ n -/
#guard_msgs in
#check Nat.le_of_dvd

/-- info: Nat.pos_of_dvd_of_pos {m n : Nat} (H1 : m ∣ n) (H2 : 0 < n) : 0 < m -/
#guard_msgs in
#check Nat.pos_of_dvd_of_pos

/-- info: Nat.dvd_add {a b c : Nat} (h₁ : a ∣ b) (h₂ : a ∣ c) : a ∣ b + c -/
#guard_msgs in
#check Nat.dvd_add

/-- info: Nat.dvd_antisymm {m n : Nat} : m ∣ n → n ∣ m → m = n -/
#guard_msgs in
#check Nat.dvd_antisymm

/-- info: 'Nat.dvd_trans' depends on axioms: [propext] -/
#guard_msgs in
#print axioms Nat.dvd_trans

/-- info: 'Nat.le_of_dvd' depends on axioms: [propext] -/
#guard_msgs in
#print axioms Nat.le_of_dvd

end LibraryCards
