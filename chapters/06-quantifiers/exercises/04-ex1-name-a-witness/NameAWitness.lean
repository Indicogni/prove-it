-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# NameAWitness
Warm-up 06-04-ex1. A worked proof names the witness of an `∃` with `exists`; the next two
statements ask you to name one yourself: a quotient for a divisibility, and a member of a list.
`decide` and `trivial` are turned off here, because on these closed statements they would settle
the goal without anyone naming a witness.
-/
namespace NameAWitness

/-- Worked proof: some number times itself is 49. -/
theorem square_49 : ∃ n : Nat, n * n = 49 := by
  exists 7

/-- On `Nat`, `7 ∣ 91` means "there is a `c` with `91 = 7 * c`". -/
-- >>> GAP g1 (warm-up): prove that 7 divides 91 by naming the witness.
theorem seven_divides_91 : 7 ∣ 91 := by
  sorry -- GAP
-- <<< GAP g1

/-- `∃ x ∈ xs, P x` means "there is an `x` with `x ∈ xs` and `P x`". -/
-- >>> GAP g2 (warm-up): prove that some member of the list is above 6.
theorem big_member : ∃ x ∈ [3, 8, 5], x > 6 := by
  sorry -- GAP
-- <<< GAP g2

end NameAWitness
