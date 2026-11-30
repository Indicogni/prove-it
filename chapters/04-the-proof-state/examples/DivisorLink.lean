-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# DivisorLink
Divisibility on `Nat`, lesson 04-01. `a ∣ b` is read "a divides b". The objects here are numbers,
not statements, and the hypotheses are divisibility facts about them. Read each proof state: which
names are objects, which are hypotheses, and what is the goal?
-/
namespace DivisorLink

/-- Two links of a chain, `a ∣ b` and `b ∣ c`. Which library fact joins them into the goal? -/
theorem dvd_link (a b c : Nat) (hab : a ∣ b) (hbc : b ∣ c) : a ∣ c := by
  exact Nat.dvd_trans hab hbc -- @at d1 -- @safe

/-- No hypotheses at all, only an object. What does the context hold? -/
theorem dvd_self (a : Nat) : a ∣ a := by
  exact Nat.dvd_refl a -- @at d2 -- @safe

end DivisorLink
