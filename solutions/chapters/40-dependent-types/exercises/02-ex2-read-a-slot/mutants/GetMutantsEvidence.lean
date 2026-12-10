-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# GetMutantsEvidence
Maintainer evidence for 40-02-ex2 (the vacuity guard cannot write a constant `get` for a type
variable `α`). Two wrong definitions of `get` and, for each, the negation of a locked theorem at a
concrete instance, so the locked theorem fails on it. `getFirst` returns the first reading for every
slot; `getStuck` reads slot `k + 1` as slot 0 of the rest. Both still satisfy `get_zero`.
-/
namespace GetMutantsEvidence

/-- A list of exactly `n` values of type `α`: the length is part of the type. -/
inductive Vec (α : Type) : Nat → Type where
  | nil : Vec α 0
  | cons {n : Nat} (a : α) (xs : Vec α n) : Vec α (n + 1)

/-- Mutant 1: every slot reads the first reading. -/
def Vec.getFirst {α : Type} {n : Nat} : Vec α n → Fin n → α
  | cons a _, _ => a

/-- Mutant 2: slot `k + 1` reads slot 0 of the rest. -/
def Vec.getStuck {α : Type} {n : Nat} : Vec α n → Fin n → α
  | cons a _, ⟨0, _⟩ => a
  | cons _ ys, ⟨_ + 1, h⟩ => ys.getStuck ⟨0, by omega⟩

/-- `get_last` fails on mutant 1: slot 2 of 4, 8, 15 reads 4. -/
theorem first_breaks_get_last :
    (Vec.cons 4 (Vec.cons 8 (Vec.cons 15 Vec.nil))).getFirst ⟨2, by decide⟩ ≠ 15 := by
  decide

/-- `get_last` fails on mutant 2: slot 2 of 4, 8, 15 reads 8. -/
theorem stuck_breaks_get_last :
    (Vec.cons 4 (Vec.cons 8 (Vec.cons 15 Vec.nil))).getStuck ⟨2, by decide⟩ ≠ 15 := by
  decide

/-- `get_succ` fails on mutant 1 at the batch 5, 7 and `k = 0`. -/
theorem first_breaks_get_succ :
    (Vec.cons 5 (Vec.cons 7 Vec.nil)).getFirst ⟨1, by decide⟩ ≠
      (Vec.cons 7 Vec.nil).getFirst ⟨0, by decide⟩ := by
  decide

end GetMutantsEvidence
