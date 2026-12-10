-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# EmptySlots
Lesson 40-02. `Fin 0` has no values. How many cases does a function out of `Fin 0` need, and how
many such functions are there? The second half writes `get` with a row for the empty vector:
what can that row return?
-/
namespace EmptySlots

/-- A list of exactly `n` values of type `α`: the length is part of the type. -/
inductive Vec (α : Type) : Nat → Type where
  | nil : Vec α 0
  | cons {n : Nat} (a : α) (xs : Vec α n) : Vec α (n + 1)

/-- A reading for every slot of an empty batch. -/
def noReading : Fin 0 → Nat := by
  nofun

/-- Any two functions out of `Fin 0` are equal. -/
theorem fin_zero_funs_eq (f g : Fin 0 → Nat) : f = g := by
  funext i
  exact nomatch i

/-- `get` with the row for the empty vector written out. -/
def Vec.get {α : Type} {n : Nat} : Vec α n → Fin n → α
  | nil, i => nomatch i
  | cons a _, ⟨0, _⟩ => a
  | cons _ ys, ⟨k + 1, h⟩ => ys.get ⟨k, by omega⟩

/-- info: 7 -/
#guard_msgs in
#eval (Vec.cons 5 (Vec.cons 7 Vec.nil)).get 1

end EmptySlots
