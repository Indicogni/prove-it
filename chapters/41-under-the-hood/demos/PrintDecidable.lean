-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# PrintDecidable
Lesson 41-04: what `Decidable p` is on this toolchain. Read the fields: what does a value of
`Decidable p` hold, and what does the second field promise about the first?
-/
namespace PrintDecidable

/--
info: class Decidable (p : Prop) : Type
number of parameters: 1
fields:
  Decidable.decide : Bool
  Decidable.reflects_decide : (decide p).Reflects p
constructor:
  Decidable.intro {p : Prop} (decide : Bool) (reflects_decide : decide.Reflects p) : Decidable p
-/
#guard_msgs in
#print Decidable

/--
info: @[reducible] def Bool.Reflects : Bool → Prop → Prop :=
fun x x_1 =>
  match x, x_1 with
  | false, p => ¬p
  | true, p => p
-/
#guard_msgs in
#print Bool.Reflects

/-- info: @isTrue : {p : Prop} → p → Decidable p -/
#guard_msgs in
#check @isTrue

/-- info: @isFalse : {p : Prop} → ¬p → Decidable p -/
#guard_msgs in
#check @isFalse

end PrintDecidable
