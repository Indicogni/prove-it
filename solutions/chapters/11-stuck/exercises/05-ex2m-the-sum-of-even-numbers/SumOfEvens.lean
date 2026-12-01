-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# SumOfEvens
Core (math) for lesson 11-05. The sum of the first `n` even numbers, 2 + 4 + ⋯ + 2n, is a product
of two consecutive numbers. An induction on that claim gets stuck; which stronger claim carries
it?
-/
namespace SumOfEvens

/-- The sum of the first `n` even numbers, 2 + 4 + ⋯ + 2n (0 when `n` is 0). -/
def sumEven : Nat → Nat
  | 0 => 0
  | n + 1 => sumEven n + 2 * (n + 1)

/-- The stronger statement: which product the sum is. -/
theorem sumEven_eq (n : Nat) : sumEven n = n * (n + 1) := by
  induction n with
  | zero => rfl
  | succ m ih =>
    -- >>> GAP g1 (core): open one step of sumEven, use ih, multiply out, then omega.
    rw [sumEven, ih]
    simp only [Nat.add_mul, Nat.mul_add]
    omega
    -- <<< GAP g1

/-- The claim you wanted: the sum is `k * (k + 1)` for some `k`. -/
-- >>> GAP g2 (core): name the k, and use sumEven_eq.
theorem sumEven_pronic (n : Nat) : ∃ k, sumEven n = k * (k + 1) := by
  exact ⟨n, sumEven_eq n⟩
-- <<< GAP g2

end SumOfEvens
