-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# LibraryCards
The `#check` cards for the library facts chapter 04 uses (AUTHORING §3.7 rule 6). `Nat.dvd_refl` and
`Nat.dvd_trans` were introduced in lesson 03-04; this file repeats their cards for reference.
`Nat.dvd_add` is new in lesson 04-03. The last command lists the axioms `Nat.dvd_trans` rests on.
Each output is pinned with `#guard_msgs`.
-/
namespace LibraryCards

/-- info: Nat.dvd_refl (a : Nat) : a ∣ a -/
#guard_msgs in
#check Nat.dvd_refl

/-- info: Nat.dvd_trans {a b c : Nat} (h₁ : a ∣ b) (h₂ : b ∣ c) : a ∣ c -/
#guard_msgs in
#check Nat.dvd_trans

/-- info: Nat.dvd_add {a b c : Nat} (h₁ : a ∣ b) (h₂ : a ∣ c) : a ∣ b + c -/
#guard_msgs in
#check Nat.dvd_add

/-- info: 'Nat.dvd_trans' depends on axioms: [propext] -/
#guard_msgs in
#print axioms Nat.dvd_trans

end LibraryCards
