-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# DivisorChainTerm
The divisor chain on `Nat` of lesson 04-04, from `a ∣ b`, `b ∣ c` and `c ∣ d` to `a ∣ d`, written
as one term with no `by` and no `have`. The forward script of lesson 04-04 names the middle fact
`a ∣ c` first. Does this term need that name? What does `#print` show for it?
-/
namespace DivisorChainTerm

theorem dvd_chain_term (a b c d : Nat) (hab : a ∣ b) (hbc : b ∣ c) (hcd : c ∣ d) : a ∣ d :=
  Nat.dvd_trans (Nat.dvd_trans hab hbc) hcd

/--
info: theorem DivisorChainTerm.dvd_chain_term : ∀ (a b c d : Nat), a ∣ b → b ∣ c → c ∣ d → a ∣ d :=
fun a b c d hab hbc hcd => Nat.dvd_trans (Nat.dvd_trans hab hbc) hcd
-/
#guard_msgs in
#print dvd_chain_term

end DivisorChainTerm
