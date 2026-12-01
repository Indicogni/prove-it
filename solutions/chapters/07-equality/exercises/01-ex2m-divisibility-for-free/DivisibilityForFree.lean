-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# DivisibilityForFree
Core exercise (math lens) 07-01-ex2m. `a ∣ b`, read "a divides b", is defined as `∃ c, b = a * c`
(lesson 05-01's `#print Nat.instDvd`). After you name the witness `c`, Lean is left with the
equation `b = a * c`, and it tries to close it by computation. Two facts here close that way; the
third does not compute, so it needs a fact, which this file hands in as a hypothesis.
-/
namespace DivisibilityForFree

/-- Every number divides `0`. -/
-- >>> GAP g1 (core): name the number `c` with `0 = d * c`.
theorem dvd_zero_free' (d : Nat) : d ∣ 0 := by
  exists 0
-- <<< GAP g1

/-- `a` divides every multiple of `a`. -/
-- >>> GAP g2 (core): name the number `c` with `a * b = a * c`.
theorem dvd_mul_free (a b : Nat) : a ∣ a * b := by
  exists b
-- <<< GAP g2

/-- Every number divides itself, with the fact it needs handed in as `hone`. -/
-- >>> GAP g3 (core): name the witness, then close what is left with one instance of `hone`.
theorem dvd_self_of (hone : ∀ n : Nat, n = n * 1) (d : Nat) : d ∣ d := by
  exists 1
  exact hone d
-- <<< GAP g3

/-- Witness: `dvd_self_of` applied to the library's proof of its hypothesis (lesson 07-02
introduces `Nat.mul_one` and `Eq.symm`) and to the number `6`. -/
theorem dvd_self_of_witness : 6 ∣ 6 :=
  dvd_self_of (fun n => (Nat.mul_one n).symm) 6

end DivisibilityForFree
