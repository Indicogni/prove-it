-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# HourMod12
On a clock face, 13 o'clock and 1 o'clock are the same position. `Hour` stores a count of hours,
and its `==` compares positions on the clock, that is, the counts modulo 12. Is `==` here the
same relation as `=`? Can a `LawfulBEq Hour` instance exist?
-/
namespace HourMod12

structure Hour where
  count : Nat
  deriving Repr

instance : BEq Hour where
  beq a b := a.count % 12 == b.count % 12

/-- info: true -/
#guard_msgs in
#eval (⟨13⟩ : Hour) == ⟨1⟩

theorem thirteen_ne_one : (⟨13⟩ : Hour) ≠ ⟨1⟩ := by
  intro h
  cases h

theorem hour_not_lawful : ¬ LawfulBEq Hour := by
  intro h
  exact thirteen_ne_one (h.eq_of_beq (by decide))

end HourMod12
