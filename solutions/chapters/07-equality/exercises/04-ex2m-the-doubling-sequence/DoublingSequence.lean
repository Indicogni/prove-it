-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# DoublingSequence
Core item for lesson 07-04, math lens. A sequence of natural numbers is a function `Nat → Nat`,
and two sequences are equal when they agree term by term. Two such identities: the doubled
numbers, and the products `(n + 1) * n` of consecutive numbers. Core `Nat` only; the library
facts are `Nat.mul_comm`, `Nat.two_mul`, `Nat.mul_add` and `Nat.mul_one` (07-02).
-/
namespace DoublingSequence

/-- The sequence `n * 2` is the sequence `n + n`. -/
theorem seq_double : (fun n : Nat => n * 2) = (fun n => n + n) := by
  -- >>> GAP g1 (core): name the index, then rewrite until both sides are the same.
  funext n
  rw [Nat.mul_comm, Nat.two_mul]
  -- <<< GAP g1

/-- The products of consecutive numbers: `(n + 1) * n` is `n * n + n`, term by term. -/
theorem seq_consecutive_product : (fun n : Nat => (n + 1) * n) = (fun n => n * n + n) := by
  -- >>> GAP g2 (core): name the index, then multiply out.
  funext n
  rw [Nat.mul_comm, Nat.mul_add, Nat.mul_one]
  -- <<< GAP g2

end DoublingSequence
