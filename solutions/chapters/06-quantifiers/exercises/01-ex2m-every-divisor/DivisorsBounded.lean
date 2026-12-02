-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# DivisorsBounded
Core 06-01-ex2m (math variant). Every divisor of a positive number `n` is at most `n`, so `n` has
only finitely many divisors. The first theorem proves it for every positive `n`; the second uses
the first as a function at `n := 30`. Everything is about `Nat`.
-/
namespace DivisorsBounded

/-- Every divisor of a positive number `n` is at most `n`. -/
-- >>> GAP g1 (core): name an arbitrary d and its hypothesis, then bound d.
theorem divisors_bounded (n : Nat) (hn : 0 < n) : ∀ d, d ∣ n → d ≤ n := by
  intro d hd
  exact Nat.le_of_dvd hn hd
-- <<< GAP g1

/-- Every divisor of 30 is at most 30. -/
-- >>> GAP g2 (core): apply divisors_bounded to 30 and a proof that 30 is positive.
theorem thirty_bound : ∀ d : Nat, d ∣ 30 → d ≤ 30 := by
  exact divisors_bounded 30 (by decide)
-- <<< GAP g2

/-- Witness for `divisors_bounded`: the theorem itself at `n := 12`; `decide` proves the
hypothesis `0 < 12`. -/
theorem divisors_bounded_witness : ∀ d : Nat, d ∣ 12 → d ≤ 12 :=
  divisors_bounded 12 (by decide)

end DivisorsBounded
