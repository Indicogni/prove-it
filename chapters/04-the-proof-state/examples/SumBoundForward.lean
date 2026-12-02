-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# SumBoundForward
Lesson 04-04, on `Nat`. A common divisor `d` of `a` and `b` divides `a + b` (`Nat.dvd_add`), and a
divisor of a positive number is at most that number (`Nat.le_of_dvd`). `sum_bound` names the fact
`d ∣ a + b` once and uses it twice. `sum_le_suffices` and `sum_le_from` state the last step first,
one with a tactic block and one with a term. What does the context hold right before each proof's
last line? Nothing here is about `Int`.
-/
namespace SumBoundForward

theorem sum_bound (d a b : Nat) (hpos : 0 < a + b) (hda : d ∣ a) (hdb : d ∣ b) :
    d ∣ a + b ∧ d ≤ a + b := by
  have hsum : d ∣ a + b := Nat.dvd_add hda hdb -- @at q1 -- @safe
  show d ∣ a + b ∧ d ≤ a + b -- @at q2 -- @safe
  exact ⟨hsum, Nat.le_of_dvd hpos hsum⟩ -- @at q3 -- @safe

theorem sum_le_suffices (d a b : Nat) (hpos : 0 < a + b) (hda : d ∣ a) (hdb : d ∣ b) :
    d ≤ a + b := by
  suffices hsum : d ∣ a + b by -- @at r1 -- @choice
    exact Nat.le_of_dvd hpos hsum -- @at r2 -- @safe
  exact Nat.dvd_add hda hdb -- @at r3 -- @safe

theorem sum_le_from (d a b : Nat) (hpos : 0 < a + b) (hda : d ∣ a) (hdb : d ∣ b) :
    d ≤ a + b := by
  suffices hsum : d ∣ a + b from Nat.le_of_dvd hpos hsum -- @at f1 -- @choice
  exact Nat.dvd_add hda hdb -- @at f2 -- @safe

end SumBoundForward
