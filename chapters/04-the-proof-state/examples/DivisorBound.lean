-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# DivisorBound
Divisibility on `Nat`, lesson 04-01. `m ∣ n` is read "m divides n". The objects here are numbers,
not statements, and the hypotheses are facts about them. Read each proof state: which names are
objects, which are hypotheses, and what is the goal?
-/
namespace DivisorBound

/-- A divisor of a positive number, and a bound to prove. Which library fact ends in the goal? -/
theorem dvd_le (m n : Nat) (hn : 0 < n) (h : m ∣ n) : m ≤ n := by
  exact Nat.le_of_dvd hn h -- @at d1 -- @safe

/-- No hypotheses at all, only an object. What does the context hold? -/
theorem dvd_self (a : Nat) : a ∣ a := by
  exact Nat.dvd_refl a -- @at d2 -- @safe

end DivisorBound
