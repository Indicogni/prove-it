-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# MatchOnVariable
Lesson 40-02. `xs` and `i` both mention the length `n`. These definitions and this proof match
on `n` itself, a variable, not on the vector. Look at the types of `xs` and `i` in each case: do
they change when only `n` is matched?
-/
namespace MatchOnVariable

/-- A list of exactly `n` values of type `α`: the length is part of the type. -/
inductive Vec (α : Type) : Nat → Type where
  | nil : Vec α 0
  | cons {n : Nat} (a : α) (xs : Vec α n) : Vec α (n + 1)

/-- The first value of a vector that has at least one. -/
def Vec.head {α : Type} {n : Nat} : Vec α (n + 1) → α
  | cons a _ => a

/-- The first value of a batch, given any slot of it as evidence that the batch is not empty.
The match is on the length `n`; the vector and the slot are not mentioned in the patterns. -/
def firstOf {α : Type} {n : Nat} (xs : Vec α n) (i : Fin n) : α :=
  match n with
  | 0 => nomatch i
  | _ + 1 => xs.head

/-- info: 5 -/
#guard_msgs in
#eval firstOf (Vec.cons 5 (Vec.cons 7 Vec.nil)) 1

/-- A batch with a slot has a positive length. After `cases n`, what are the types of `xs` and
`i` in each case? -/
theorem pos_of_slot {α : Type} {n : Nat} (xs : Vec α n) (i : Fin n) : 0 < n := by
  cases n -- @at v1
  · exact nomatch i -- @at v2
  · omega -- @at v3

end MatchOnVariable
