-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# MatchForgetsFin
Lesson 40-02 (M43). `get xs i` reads position `i` of a vector. This version matches on the
vector and on the number inside `i`, `i.val`. In the second branch it must build a smaller index
for the tail, with a proof that it is in range. Read the facts `omega` lists: does it know that
`i.val` is `k + 1`?
-/
namespace MatchForgetsFin

/-- A list of exactly `n` values of type `α`: the length is part of the type. -/
inductive Vec (α : Type) : Nat → Type where
  | nil : Vec α 0
  | cons {n : Nat} (a : α) (xs : Vec α n) : Vec α (n + 1)

/-- The value at position `i`, matching on the number inside `i`. -/
def Vec.get {α : Type} {n : Nat} (xs : Vec α n) (i : Fin n) : α :=
  match xs, i.val with
  | cons a _, 0 => a
  | cons _ ys, k + 1 => ys.get ⟨k, by omega⟩

end MatchForgetsFin
