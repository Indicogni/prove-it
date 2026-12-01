-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- @readonly
/-!
# UniverseGlimpse
`#check` on a constructor of `List` shows `Type u_1` where you might expect `Type`. What is the type
of `Nat`, of `List Nat`, of `Type` itself, and of `Prop`, where statements live?
Read-only: shown in lesson 02-05's `:::deeper` fold; chapter 41 explains universes.
-/
namespace UniverseGlimpse

/-- info: @List.cons : {α : Type u_1} → α → List α → List α -/
#guard_msgs in
#check @List.cons

/-- info: Nat : Type -/
#guard_msgs in
#check Nat

/-- info: List Nat : Type -/
#guard_msgs in
#check List Nat

/-- info: Type : Type 1 -/
#guard_msgs in
#check Type

/-- info: Prop : Type -/
#guard_msgs in
#check Prop

/-- info: Prop : Type -/
#guard_msgs in
#check Sort 0

/-- info: Type : Type 1 -/
#guard_msgs in
#check Sort 1

/-- info: List.{u} (α : Type u) : Type u -/
#guard_msgs in
#check List

end UniverseGlimpse
