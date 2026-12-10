-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# TypeEquationStuck
Lesson 40-04. Equality takes one type and two values of it. The two types `Vec Nat (0 + n)` and
`Vec Nat n` are equal by a proof, and a vector can be moved along that proof. Taking the equation
`0 + n = n` apart is another matter: what does `cases` need to see on one side? And can `cases` take
an `HEq` apart while the two types differ?
-/
namespace TypeEquationStuck

/-- A list of exactly `n` values of type `α`: the length is part of the type. -/
inductive Vec (α : Type) : Nat → Type where
  | nil : Vec α 0
  | cons {n : Nat} (a : α) (xs : Vec α n) : Vec α (n + 1)

/-- Forget the length: the values, in order, as a list. -/
def Vec.toList {α : Type} {n : Nat} : Vec α n → List α
  | nil => []
  | cons a xs => a :: xs.toList

/-- info: @Eq : {α : Sort u_1} → α → α → Prop -/
#guard_msgs in
#check @Eq

/-- info: fun n => congrArg (Vec Nat) (Nat.zero_add n) : ∀ (n : Nat), Vec Nat (0 + n) = Vec Nat n -/
#guard_msgs in
#check fun (n : Nat) => congrArg (Vec Nat) (Nat.zero_add n)

/--
error: Dependent elimination failed: Failed to solve equation
  n = 0 + n
-/
#guard_msgs in
example {n : Nat} (h : 0 + n = n) (xs : Vec Nat (0 + n)) :
    (cast (congrArg (Vec Nat) h) xs).toList = xs.toList := by
  cases h

/--
error: Dependent elimination failed: Failed to solve equation
  Vec Nat q = Vec Nat p
-/
#guard_msgs in
example {p q : Nat} (h : p = q) (xs : Vec Nat p) (ys : Vec Nat q) (hxy : HEq xs ys) :
    HEq (Vec.cons 1 xs) (Vec.cons 1 ys) := by
  cases hxy

end TypeEquationStuck
