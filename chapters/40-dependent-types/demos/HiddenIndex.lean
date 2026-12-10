-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# HiddenIndex
The chapter 40 hook (lessons 40-03 and 40-01). `xs` is a vector of length `n`, and `h` says that
`n` is 2. The goal does not even show `n`. Rewriting with `h` looks harmless, and the equation is
true. Lean refuses. Where in the goal is `n` hiding, and what would the rewrite have built?
-/
namespace HiddenIndex

/-- A list of exactly `n` values of type `α`: the length is part of the type. -/
inductive Vec (α : Type) : Nat → Type where
  | nil : Vec α 0
  | cons {n : Nat} (a : α) (xs : Vec α n) : Vec α (n + 1)

/-- Forget the length: the values, in order, as a list. -/
def Vec.toList {α : Type} {n : Nat} : Vec α n → List α
  | nil => []
  | cons a xs => a :: xs.toList

/-- info: fun n xs => @List.length Nat (@Vec.toList Nat n xs) : (n : Nat) → Vec Nat n → Nat -/
#guard_msgs in
set_option pp.explicit true in
#check fun (n : Nat) (xs : Vec Nat n) => xs.toList.length

theorem two_values {n : Nat} (xs : Vec Nat n) (h : n = 2) : xs.toList.length = 2 := by
  rw [h]

/-- info: @Eq.mpr : {α β : Sort u_1} → α = β → β → α -/
#guard_msgs in
#check @Eq.mpr

end HiddenIndex
