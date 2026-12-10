-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# EvenPredicates
Core 41-03-ex2m, math lens: two definitions of the same set. A number is even when it leaves
remainder 0 on division by 2, or when it is twice some number. As predicates on `Nat`, the two
are equal; prove it, then move any statement about sets of numbers from one to the other.
-/
namespace EvenPredicates

/-- The two definitions of "even" are one predicate. On paper: the same set. -/
theorem evens_eq : (fun n : Nat => n % 2 = 0) = (fun n => ∃ k, n = 2 * k) := by
  -- >>> GAP g1 (core): the two predicates are one predicate.
  funext n
  apply propext
  constructor
  · intro h
    exact ⟨n / 2, by omega⟩
  · intro h
    obtain ⟨k, hk⟩ := h
    omega
  -- <<< GAP g1

/-- Whatever a statement `P` says about the first set of evens, it says about the second. -/
theorem transport_even (P : (Nat → Prop) → Prop) (h : P (fun n => n % 2 = 0)) :
    P (fun n => ∃ k, n = 2 * k) := by
  -- >>> GAP g2 (core): any statement about the first set holds of the second.
  rw [← evens_eq]
  exact h
  -- <<< GAP g2

/-- Witness: `transport_even` with the statement "6 is in the set". -/
theorem transport_even_witness : ∃ k, 6 = 2 * k :=
  transport_even (fun S => S 6) (by decide)

end EvenPredicates
