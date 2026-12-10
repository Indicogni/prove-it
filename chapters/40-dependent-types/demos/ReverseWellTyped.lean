-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ReverseWellTyped
Lesson 40-05. `snoc` puts a value at the end of a vector and `reverse` is built from it. Read the
two types `#check` prints, then the type of the statement "reversing twice gives back the vector".
Does Lean accept the statement as a proposition, or does it ask for a cast, as `append` with the
empty vector on the right did in lesson 40-04?
-/
namespace ReverseWellTyped

/-- A list of exactly `n` values of type `α`: the length is part of the type. -/
inductive Vec (α : Type) : Nat → Type where
  | nil : Vec α 0
  | cons {n : Nat} (a : α) (xs : Vec α n) : Vec α (n + 1)

/-- Put `b` at the end: one value more. -/
def Vec.snoc {α : Type} {n : Nat} : Vec α n → α → Vec α (n + 1)
  | nil, b => cons b nil
  | cons a xs, b => cons a (xs.snoc b)

/-- The values in the opposite order: reverse the rest, then put the first value at the end. -/
def Vec.reverse {α : Type} {n : Nat} : Vec α n → Vec α n
  | nil => nil
  | cons a xs => xs.reverse.snoc a

/-- info: @Vec.snoc : {α : Type} → {n : Nat} → Vec α n → α → Vec α (n + 1) -/
#guard_msgs in
#check @Vec.snoc

/-- info: @Vec.reverse : {α : Type} → {n : Nat} → Vec α n → Vec α n -/
#guard_msgs in
#check @Vec.reverse

/-- info: ∀ (n : Nat) (xs : Vec Nat n), xs.reverse.reverse = xs : Prop -/
#guard_msgs in
#check ∀ (n : Nat) (xs : Vec Nat n), xs.reverse.reverse = xs

end ReverseWellTyped
