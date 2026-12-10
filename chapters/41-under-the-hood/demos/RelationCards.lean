-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# RelationCards
Lesson 41-00: the three fields of `Equivalence r`, each read off a hypothesis `h : Equivalence r`,
and the way core Lean prints a class. Read each type as a sentence: what goes in, what comes out.
-/
namespace RelationCards

section
variable {α : Type} (r : α → α → Prop) (h : Equivalence r) (x y z : α)

/-- info: h.refl x : r x x -/
#guard_msgs in
#check h.refl x

/-- info: h.symm : r x y → r y x -/
#guard_msgs in
#check (h.symm : r x y → r y x)

/-- info: h.trans : r x y → r y z → r x z -/
#guard_msgs in
#check (h.trans : r x y → r y z → r x z)

end

/-- Two timestamps, in seconds, fall in the same minute when division by 60 agrees. -/
def sameMinute (a b : Nat) : Prop := a / 60 = b / 60

/-- The minute buckets: the relation together with its three laws. -/
def minuteSetoid : Setoid Nat :=
  ⟨sameMinute, ⟨fun _ => rfl, fun h => h.symm, fun h₁ h₂ => h₁.trans h₂⟩⟩

/-- info: Quotient.mk minuteSetoid 61 : Quotient minuteSetoid -/
#guard_msgs in
#check Quotient.mk minuteSetoid 61

end RelationCards
