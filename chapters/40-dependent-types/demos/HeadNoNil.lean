-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# HeadNoNil
Lesson 40-02. `head` takes a vector whose length has the form `n + 1` and lists one case only,
`cons`. A `match` that leaves out a constructor usually gets "Missing cases". Does this one?
And what does Lean say when `head` is applied to the empty vector?
-/
namespace HeadNoNil

/-- A list of exactly `n` values of type `α`: the length is part of the type. -/
inductive Vec (α : Type) : Nat → Type where
  | nil : Vec α 0
  | cons {n : Nat} (a : α) (xs : Vec α n) : Vec α (n + 1)

/-- The first value of a vector that has at least one. -/
def Vec.head {α : Type} {n : Nat} : Vec α (n + 1) → α
  | cons a _ => a

/-- Everything after the first value. -/
def Vec.tail {α : Type} {n : Nat} : Vec α (n + 1) → Vec α n
  | cons _ xs => xs

/-- info: @Vec.head : {α : Type} → {n : Nat} → Vec α (n + 1) → α -/
#guard_msgs in
#check @Vec.head

/-- info: 5 -/
#guard_msgs in
#eval (Vec.cons 5 (Vec.cons 7 Vec.nil)).head

/--
error: Application type mismatch: The argument
  Vec.nil
has type
  Vec Nat 0
but is expected to have type
  Vec ?m.4 (?m.5 + 1)
in the application
  Vec.nil.head
-/
#guard_msgs in
#check (Vec.nil : Vec Nat 0).head

end HeadNoNil
