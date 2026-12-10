-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# SameValue
Warm-up 41-04-ex1. A nonzero number is a pair: a natural number and a proof that it is not 0.
When are two such pairs equal? You prove that the proof part never decides it. Nothing here is
about how a program would store the pair.
-/
namespace SameValue

/-- A natural number packed with a proof that it is not 0. -/
def NonZero : Type := {n : Nat // n ≠ 0}

/-- One number, two proofs that it is not 0: the two pairs are the same pair. -/
theorem same_point (a : Nat) (h₁ h₂ : a ≠ 0) : (⟨a, h₁⟩ : NonZero) = ⟨a, h₂⟩ := by
  -- >>> GAP g1 (warm-up): the two sides differ only in their proofs.
  rfl
  -- <<< GAP g1

/-- Two nonzero numbers with the same number inside are equal, whatever their proofs. -/
theorem val_ext (x y : NonZero) (h : x.1 = y.1) : x = y := by
  -- >>> GAP g2 (warm-up): take both pairs apart, then use the equation of their numbers.
  cases x
  cases y
  cases h
  rfl
  -- <<< GAP g2

/-- Witness: `same_point` at 5, with one proof by `decide` and one built by hand. -/
theorem same_point_witness :
    (⟨5, by decide⟩ : NonZero) = ⟨5, fun h => nomatch h⟩ :=
  same_point 5 (by decide) (fun h => nomatch h)

/-- Witness: `val_ext` on two pairs around 7, with proofs written in two ways. -/
theorem val_ext_witness : (⟨7, by decide⟩ : NonZero) = ⟨7, fun h => nomatch h⟩ :=
  val_ext ⟨7, by decide⟩ ⟨7, fun h => nomatch h⟩ rfl

end SameValue
