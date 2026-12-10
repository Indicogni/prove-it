-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# VecFamily
Lesson 40-01. `Vec α n` is a list of exactly `n` values of type `α`. Compare it with the rules
of `Ev` from lesson 08-06. Before you read the output: how many parameters does each family have,
what type does `Vec Nat` have on its own, and what type does `#check` print for a vector of two
numbers built from `cons` and `nil`?
-/
namespace VecFamily

/-- A list of exactly `n` values of type `α`: the length is part of the type. -/
inductive Vec (α : Type) : Nat → Type where
  | nil : Vec α 0
  | cons {n : Nat} (a : α) (xs : Vec α n) : Vec α (n + 1)

/-- The even numbers as rules, as in lesson 08-06. -/
inductive Ev : Nat → Prop where
  | zero : Ev 0
  | add_two {n : Nat} : Ev n → Ev (n + 2)

/--
info: inductive VecFamily.Vec : Type → Nat → Type
number of parameters: 1
constructors:
VecFamily.Vec.nil : {α : Type} → Vec α 0
VecFamily.Vec.cons : {α : Type} → {n : Nat} → α → Vec α n → Vec α (n + 1)
-/
#guard_msgs in
#print Vec

/--
info: inductive VecFamily.Ev : Nat → Prop
number of parameters: 0
constructors:
VecFamily.Ev.zero : Ev 0
VecFamily.Ev.add_two : ∀ {n : Nat}, Ev n → Ev (n + 2)
-/
#guard_msgs in
#print Ev

/-- info: Vec Nat : Nat → Type -/
#guard_msgs in
#check Vec Nat

/-- info: Vec.cons 5 (Vec.cons 7 Vec.nil) : Vec Nat (0 + 1 + 1) -/
#guard_msgs in
#check Vec.cons 5 (Vec.cons 7 Vec.nil)

/-- The same vector, with the length written as Lean will be asked to check it. -/
def fiveSeven : Vec Nat 2 := Vec.cons 5 (Vec.cons 7 Vec.nil)

/-- Forget the length: the values, in order, as a list. -/
def Vec.toList {α : Type} {n : Nat} : Vec α n → List α
  | nil => []
  | cons a xs => a :: xs.toList

/-- info: [5, 7] -/
#guard_msgs in
#eval fiveSeven.toList

/-- The list a vector forgets to has exactly the length the type promised. -/
theorem toList_length {α : Type} {n : Nat} (xs : Vec α n) : xs.toList.length = n := by
  induction xs with
  | nil => rfl
  | cons a xs ih => simp [Vec.toList, ih]

end VecFamily
