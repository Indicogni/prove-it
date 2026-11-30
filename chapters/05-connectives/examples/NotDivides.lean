-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# NotDivides
The math half of lesson 05-03's pair "proving a negation": a negation that does real work. If
`a` divides `b` but not `b + c`, then `a` does not divide `c`, because a divisor of `b` and `c`
divides their sum (the core lemma `Nat.dvd_add`). The proof assumes `a ∣ c` and reaches `False`,
the same moves as the code half, `NotEditor.lean`. Core `Nat` only; nothing about `Int`.
-/
namespace NotDivides

/-- A divisor of `b` that fails to divide `b + c` cannot divide `c`. -/
theorem not_dvd_of_not_dvd_add (a b c : Nat) (hab : a ∣ b) (hsum : ¬ a ∣ b + c) : ¬ a ∣ c := by
  intro hac -- @at s1 -- @safe
  apply hsum -- @at s2 -- @choice
  exact Nat.dvd_add hab hac -- @at s3 -- @safe

end NotDivides
