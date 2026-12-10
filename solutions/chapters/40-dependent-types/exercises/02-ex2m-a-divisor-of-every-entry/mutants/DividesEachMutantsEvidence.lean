-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# DividesEachMutantsEvidence
Maintainer evidence for 40-02-ex2m. A plausible wrong `DividesEach`, "d divides the sum", passes
`dividesEach_nil` and makes `dvd_sum` immediate, and `dividesEach_cons` refuses it: for the entries
1 and 1, 2 divides the sum but not the first entry.
-/
namespace DividesEachMutantsEvidence

/-- A list of exactly `n` values of type `α`: the length is part of the type. -/
inductive Vec (α : Type) : Nat → Type where
  | nil : Vec α 0
  | cons {n : Nat} (a : α) (xs : Vec α n) : Vec α (n + 1)

/-- The sum of the entries. -/
def Vec.sum {n : Nat} : Vec Nat n → Nat
  | nil => 0
  | cons a xs => a + xs.sum

/-- Mutant: `d` divides the sum of the entries. -/
def DividesSum (d : Nat) {n : Nat} (xs : Vec Nat n) : Prop :=
  d ∣ xs.sum

/-- The mutant passes the empty-vector theorem. -/
theorem sum_nil (d : Nat) : DividesSum d Vec.nil :=
  Nat.dvd_mul_right d 0

/-- `dividesEach_cons` fails on the mutant at 2 and the entries 1, 1. -/
theorem sum_breaks_cons :
    ¬ (DividesSum 2 (Vec.cons 1 (Vec.cons 1 Vec.nil)) ↔ 2 ∣ 1 ∧ DividesSum 2 (Vec.cons 1 Vec.nil)) := by
  intro h
  have h2 := h.mp (by unfold DividesSum; decide)
  exact absurd h2.1 (by decide)

end DividesEachMutantsEvidence
