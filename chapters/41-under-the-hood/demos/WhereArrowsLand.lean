-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# WhereArrowsLand
Lesson 41-01: `Sort` numbers every floor, and a function type or a `∀` has a type too. Before
each `#check`, say which floor it prints. When does quantifying over `Type` climb a floor, and
when does the result stay in `Prop`?
-/
namespace WhereArrowsLand

universe u

/-- info: Type 1 : Type 2 -/
#guard_msgs in
#check Sort 2

/-- info: Type u : Type (u + 1) -/
#guard_msgs in
#check Sort (u + 1)

/-- info: (α : Type) → List α : Type 1 -/
#guard_msgs in
#check (α : Type) → List α

/-- info: ∀ (α : Type) (a : α), a = a : Prop -/
#guard_msgs in
#check ∀ α : Type, ∀ a : α, a = a

/-- info: Type → Type : Type 1 -/
#guard_msgs in
#check Type → Type

/-- info: ∀ (n : Nat), n + 0 = n : Prop -/
#guard_msgs in
#check ∀ n : Nat, n + 0 = n

/-- info: (β : Type 1) → β → β : Type 2 -/
#guard_msgs in
#check (β : Type 1) → β → β

/-- info: ∀ (β : Type 1) (b : β), b = b : Prop -/
#guard_msgs in
#check ∀ β : Type 1, ∀ b : β, b = b

end WhereArrowsLand
