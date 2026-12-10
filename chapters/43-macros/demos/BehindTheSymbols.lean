-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# BehindTheSymbols
Lesson 43-01: what three of the constants behind spine notation are defined as (`#print`), and
one sum of a `Nat` and an `Int`: where does Lean put the conversion? Outputs pinned with
`#guard_msgs`.
-/
namespace BehindTheSymbols

/--
info: @[reducible] def Ne.{u} : {α : Sort u} → α → α → Prop :=
fun {α} a b => ¬a = b
-/
#guard_msgs in
#print Ne

/--
info: @[reducible] def GT.gt.{u} : {α : Type u} → [LT α] → α → α → Prop :=
fun {α} [LT α] a b => b < a
-/
#guard_msgs in
#print GT.gt

/--
info: @[implicit_reducible] def Not : Prop → Prop :=
fun a => a → False
-/
#guard_msgs in
#print Not

/-- info: fun n x => ↑n + 1 + x : Nat → Int → Int -/
#guard_msgs in
#check fun (n : Nat) (x : Int) => n + 1 + x

end BehindTheSymbols
