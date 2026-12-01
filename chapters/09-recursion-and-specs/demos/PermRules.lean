-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# PermRules
What "is a permutation of" means in Lean: the four rules of `List.Perm`, its notation `~` after
`open List`, and `decide` checking it on lists written out in full. Also: does core Lean have a
`List.Sorted`?
-/
namespace PermRules

/-- error: Unknown constant `List.Sorted` -/
#guard_msgs in
#check List.Sorted

/--
info: inductive List.Perm.{u} : {α : Type u} → List α → List α → Prop
number of parameters: 1
constructors:
List.Perm.nil : ∀ {α : Type u}, [].Perm []
List.Perm.cons : ∀ {α : Type u} (x : α) {l₁ l₂ : List α}, l₁.Perm l₂ → (x :: l₁).Perm (x :: l₂)
List.Perm.swap : ∀ {α : Type u} (x y : α) (l : List α), (y :: x :: l).Perm (x :: y :: l)
List.Perm.trans : ∀ {α : Type u} {l₁ l₂ l₃ : List α}, l₁.Perm l₂ → l₂.Perm l₃ → l₁.Perm l₃
-/
#guard_msgs in
#print List.Perm

open List

/-- info: [3, 1, 2] ~ [1, 2, 3] : Prop -/
#guard_msgs in
#check ([3, 1, 2] ~ [1, 2, 3])

example : [3, 1, 2] ~ [1, 2, 3] := by decide
example : ¬ ([] : List Nat) ~ [5] := by decide
example : ¬ [1, 1, 2] ~ [1, 2, 2] := by decide

end PermRules
