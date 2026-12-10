-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# MatchEquationNotEnough
Lesson 40-02. `get` again, matching on the vector and on the number inside `i`, and this time
naming the equation with `h :`. Does the named equation give `omega` what it needs in the second
row?
-/
namespace MatchEquationNotEnough

/-- A list of exactly `n` values of type `α`: the length is part of the type. -/
inductive Vec (α : Type) : Nat → Type where
  | nil : Vec α 0
  | cons {n : Nat} (a : α) (xs : Vec α n) : Vec α (n + 1)

/-- The value at position `i`, matching on the number inside `i` and keeping the equation. -/
def Vec.get {α : Type} {n : Nat} (xs : Vec α n) (i : Fin n) : α :=
  match xs, h : i.val with
  | cons a _, 0 => a
  | cons _ ys, k + 1 => ys.get ⟨k, by omega⟩

end MatchEquationNotEnough
