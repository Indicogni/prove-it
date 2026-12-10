-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# TypeOfTypes
Lesson 41-01: every type has a type. Before each `#check`, say what you expect it to print. Where
does `Prop` live? What is `Sort 0`? Which line climbs a floor, and which stays where it is?
-/
namespace TypeOfTypes

/-- info: Prop : Type -/
#guard_msgs in
#check Prop

/-- info: Type : Type 1 -/
#guard_msgs in
#check Type

/-- info: Type 1 : Type 2 -/
#guard_msgs in
#check Type 1

/-- info: Prop : Type -/
#guard_msgs in
#check Sort 0

/-- info: Type : Type 1 -/
#guard_msgs in
#check Sort 1

/-- info: Nat → Prop : Type -/
#guard_msgs in
#check Nat → Prop

/-- info: Prop → Prop : Type -/
#guard_msgs in
#check Prop → Prop

/-- info: List Prop : Type -/
#guard_msgs in
#check List Prop

/-- info: List Type : Type 1 -/
#guard_msgs in
#check List Type

/-- info: (α : Type) → α → α : Type 1 -/
#guard_msgs in
#check (α : Type) → α → α

/-- info: ∀ (p : Prop), p → p : Prop -/
#guard_msgs in
#check ∀ p : Prop, p → p

/-- A structure that stores a type as one of its fields. -/
structure Box where
  carrier : Type
  val : carrier

/-- info: TypeOfTypes.Box : Type 1 -/
#guard_msgs in
#check Box

end TypeOfTypes
