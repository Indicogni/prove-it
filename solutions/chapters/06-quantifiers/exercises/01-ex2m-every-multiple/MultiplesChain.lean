-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# MultiplesChain
Core 06-01-ex2m (math variant). If `a` divides `b`, then every multiple of `b` is a multiple of
`a`. The first theorem proves it for all `a` and `b`; the second uses the first as a function at
`a := 3`, `b := 12`. Everything is about `Nat`.
-/
namespace MultiplesChain

/-- If `a` divides `b`, every multiple of `b` is a multiple of `a`. -/
-- >>> GAP g1 (core): name an arbitrary n and its hypothesis, then chain the two divisibilities.
theorem multiples_of_multiple (a b : Nat) (hab : a ∣ b) : ∀ n, b ∣ n → a ∣ n := by
  intro n hn
  exact Nat.dvd_trans hab hn
-- <<< GAP g1

/-- Every multiple of 12 is a multiple of 3. -/
-- >>> GAP g2 (core): apply multiples_of_multiple to 3, 12 and a proof that 3 divides 12.
theorem twelve_three : ∀ n : Nat, 12 ∣ n → 3 ∣ n := by
  exact multiples_of_multiple 3 12 (by decide)
-- <<< GAP g2

/-- Witness for `multiples_of_multiple`: the theorem itself at `a := 2`, `b := 4`; `decide`
proves the hypothesis `2 ∣ 4`. -/
theorem multiples_of_multiple_witness : ∀ n : Nat, 4 ∣ n → 2 ∣ n :=
  multiples_of_multiple 2 4 (by decide)

end MultiplesChain
