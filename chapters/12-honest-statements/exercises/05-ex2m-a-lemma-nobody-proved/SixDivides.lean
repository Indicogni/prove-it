-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# SixDivides
Core exercise (math) for lesson 12-05. A number divisible by 2 and by 3 is divisible by 6. A
teammate's notes state that lemma as an `axiom`, a basic principle Lean accepts without proof. It
is true; does a theorem that rests on it pass? The file proves nothing about other pairs of
divisors, or about the general fact for coprime divisors.
-/
namespace SixDivides

/-- The teammate's lemma, declared without proof. `∣` is read "divides". -/
axiom dvd_six_of_two_three' : ∀ n : Nat, 2 ∣ n → 3 ∣ n → 6 ∣ n

-- >>> GAP g1 (core): divisible by 2 and by 3 gives divisible by 6; prove it without the axiom.
theorem six_of_two_three (n : Nat) (h2 : 2 ∣ n) (h3 : 3 ∣ n) : 6 ∣ n := by
  sorry -- GAP
-- <<< GAP g1

-- >>> GAP g2 (core): every multiple of 12 is a multiple of 6.
theorem twelve (k : Nat) : 6 ∣ 12 * k := by
  sorry -- GAP
-- <<< GAP g2

/-- Witness for `six_of_two_three`: the theorem applied at `n = 6`, where both hypotheses hold. -/
theorem six_of_two_three_witness : 6 ∣ 6 :=
  six_of_two_three 6 (by decide) (by decide)

end SixDivides
