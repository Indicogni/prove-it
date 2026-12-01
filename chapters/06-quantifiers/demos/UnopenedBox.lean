-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# UnopenedBox
The hypothesis says some natural number is below zero. The proof names that number `n`, and its
property `hn`, on its first line. Where does Lean stop, and why?
-/
namespace UnopenedBox

theorem no_number_below_zero (h : ∃ n : Nat, n < 0) : False := by
  exact Nat.not_lt_zero n hn

end UnopenedBox
