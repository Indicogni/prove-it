-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ApplyLeavesMiddle
Lesson 04-03. Divisibility is transitive: from `a ∣ b` and `b ∣ c` follows `a ∣ c`. Working
backward from the goal `a ∣ c` with `Nat.dvd_trans`, Lean has to find the middle number. How many
goals does `apply` leave, and what is the odd one?
-/
namespace ApplyLeavesMiddle

theorem dvd_chain (a b c : Nat) (hab : a ∣ b) (hbc : b ∣ c) : a ∣ c := by
  apply Nat.dvd_trans -- @at m1 -- @choice
  · exact hab -- @at m2 -- @choice
  · exact hbc -- @at m3 -- @safe

theorem dvd_chain_named (a b c : Nat) (hab : a ∣ b) (hbc : b ∣ c) : a ∣ c := by
  apply Nat.dvd_trans hab -- @at n1 -- @choice
  exact hbc -- @at n2 -- @safe

end ApplyLeavesMiddle
