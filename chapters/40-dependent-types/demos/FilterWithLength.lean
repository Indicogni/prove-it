-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- @readonly
/-!
# FilterWithLength
Lesson 40-05. How many readings pass a test depends on the readings, so no length written in terms
of `n` alone fits. `filter` returns the new length together with a vector of that length: a pair
whose second part's type mentions its first. Read-only: the pair type `(k : Nat) × Vec α k` is not
taught in this course.
-/
namespace FilterWithLength

/-- A list of exactly `n` values of type `α`: the length is part of the type. -/
inductive Vec (α : Type) : Nat → Type where
  | nil : Vec α 0
  | cons {n : Nat} (a : α) (xs : Vec α n) : Vec α (n + 1)

/-- Keep the values that pass `p`, with their number. -/
def Vec.filter {α : Type} (p : α → Bool) : {n : Nat} → Vec α n → (k : Nat) × Vec α k
  | _, nil => ⟨0, nil⟩
  | _, cons a xs =>
    match xs.filter p with
    | ⟨k, ys⟩ => if p a then ⟨k + 1, cons a ys⟩ else ⟨k, ys⟩

/-- info: @Vec.filter : {α : Type} → (α → Bool) → {n : Nat} → Vec α n → (k : Nat) × Vec α k -/
#guard_msgs in
#check @Vec.filter

/-- info: 2 -/
#guard_msgs in
#eval ((Vec.cons 5 (Vec.cons 40 (Vec.cons 7 Vec.nil))).filter (fun x => decide (x < 10))).1

end FilterWithLength
