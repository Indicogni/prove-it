-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# ChooseLemmas
The `#check` cards of lesson 34-05: Pascal's rule, the edges of the triangle, its symmetry, and two
library sums over a row and down a column. Which of them would you need to prove the last two
yourself?
-/
namespace ChooseLemmas

/--
info: Nat.choose_succ_succ' (n k : ℕ) : (n + 1).choose (k + 1) = n.choose k + n.choose (k + 1)
-/
#guard_msgs in
#check Nat.choose_succ_succ'

/-- info: Nat.choose_zero_right (n : ℕ) : n.choose 0 = 1 -/
#guard_msgs in
#check Nat.choose_zero_right

/-- info: Nat.choose_self (n : ℕ) : n.choose n = 1 -/
#guard_msgs in
#check Nat.choose_self

/-- info: Nat.choose_one_right (n : ℕ) : n.choose 1 = n -/
#guard_msgs in
#check Nat.choose_one_right

/-- info: Nat.choose_succ_self (n : ℕ) : n.choose n.succ = 0 -/
#guard_msgs in
#check Nat.choose_succ_self

/-- info: @Nat.choose_symm : ∀ {n k : ℕ}, k ≤ n → n.choose (n - k) = n.choose k -/
#guard_msgs in
#check @Nat.choose_symm

/-- info: Nat.sum_range_choose (n : ℕ) : ∑ m ∈ Finset.range (n + 1), n.choose m = 2 ^ n -/
#guard_msgs in
#check Nat.sum_range_choose

/--
info: Nat.sum_Icc_choose (n k : ℕ) : ∑ m ∈ Finset.Icc k n, m.choose k = (n + 1).choose (k + 1)
-/
#guard_msgs in
#check Nat.sum_Icc_choose

end ChooseLemmas
