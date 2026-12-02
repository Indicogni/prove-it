-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# BinomialCards
More `#check` cards for lesson 34-05: the definition of `Nat.choose` and its equations, what it
returns when `k` is larger than `n`, its division formula for `k = 2`, the general binomial
expansion, and the one-term sum. Before you run the `#eval`, predict: how many 5-element subsets
does a 3-element set have? The last theorem rewrites with Pascal's rule without saying where.
-/
namespace BinomialCards

/--
info: Nat.choose.eq_def (x✝ x✝¹ : ℕ) :
  x✝.choose x✝¹ =
    match x✝, x✝¹ with
    | x, 0 => 1
    | 0, n.succ => 0
    | n.succ, k.succ => n.choose k + n.choose (k + 1)
-/
#guard_msgs in
#check Nat.choose.eq_def

/-- info: Nat.choose_zero_succ (k : ℕ) : Nat.choose 0 k.succ = 0 -/
#guard_msgs in
#check Nat.choose_zero_succ

/-- info: Nat.choose_succ_succ (n k : ℕ) : n.succ.choose k.succ = n.choose k + n.choose k.succ -/
#guard_msgs in
#check Nat.choose_succ_succ

/-- info: @Nat.choose_eq_zero_of_lt : ∀ {n k : ℕ}, n < k → n.choose k = 0 -/
#guard_msgs in
#check @Nat.choose_eq_zero_of_lt

/-- info: Nat.choose_two_right (n : ℕ) : n.choose 2 = n * (n - 1) / 2 -/
#guard_msgs in
#check Nat.choose_two_right

/--
info: add_pow.{u_1} {R : Type u_1} [CommSemiring R] (x y : R) (n : ℕ) :
  (x + y) ^ n = ∑ m ∈ Finset.range (n + 1), x ^ m * y ^ (n - m) * ↑(n.choose m)
-/
#guard_msgs (whitespace := lax) in
#check add_pow

/--
info: Finset.sum_range_one.{u_4} {M : Type u_4} [AddCommMonoid M] (f : ℕ → M) :
  ∑ k ∈ Finset.range 1, f k = f 0
-/
#guard_msgs (whitespace := lax) in
#check Finset.sum_range_one

/-- info: 0 -/
#guard_msgs in
#eval (3 : ℕ).choose 5

-- The same evaluation with an anchor, for the lesson.
#eval (3 : ℕ).choose 5 -- @at beyond

/-- Pascal's rule with neither the row nor the column named. Which entry of the goal does the
first `rw` rewrite? The next line undoes it and names them. -/
theorem second_column_step (k : ℕ) :
    (k + 1).choose 2 + (k + 1) = (k + 1 + 1).choose 2 := by
  rw [Nat.choose_succ_succ'] -- @at w1
  rw [← Nat.choose_succ_succ', Nat.choose_succ_succ' (k + 1) 1, Nat.choose_one_right]
  ring

end BinomialCards
