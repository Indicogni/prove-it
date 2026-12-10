-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# SubtypePieces
Lesson 40-00. A value of `{d : Nat // 0 < d}` is a number together with a proof about it. What
are its two fields called, and what does each one hold? Two values with the same number and
different proofs of `0 < 3`: are they equal, and how much work does Lean need to see it?
-/
namespace SubtypePieces

/--
info: structure Subtype.{u} {α : Sort u} (p : α → Prop) : Sort (max 1 u)
number of parameters: 2
fields:
  Subtype.val : α
  Subtype.property : p self.val
constructor:
  Subtype.mk.{u} {α : Sort u} {p : α → Prop} (val : α) (property : p val) : Subtype p
-/
#guard_msgs in
#print Subtype

/-- A divisor that is safe to divide by: a number with a proof that it is not zero. -/
def three : {d : Nat // 0 < d} := ⟨3, by decide⟩

/-- info: 3 -/
#guard_msgs in
#eval three.val

/-- info: three.property : 0 < three.val -/
#guard_msgs in
#check three.property

/-- Two proofs of the same fact, packed with the same number. -/
theorem same_number (h₁ h₂ : 0 < 3) :
    (⟨3, h₁⟩ : {d : Nat // 0 < d}) = ⟨3, h₂⟩ := rfl

/--
info: @Subtype.ext : ∀ {α : Sort u_1} {p : α → Prop} {a1 a2 : { x // p x }}, a1.val = a2.val → a1 = a2
-/
#guard_msgs in
#check @Subtype.ext

/-- `Sort u` ranges over the universes: `Sort 0` is `Prop`, and `Sort 1` is `Type`. -/
example : Sort 0 = Prop := rfl

/-- The universe one up from `Prop`. -/
example : Sort 1 = Type := rfl

end SubtypePieces
