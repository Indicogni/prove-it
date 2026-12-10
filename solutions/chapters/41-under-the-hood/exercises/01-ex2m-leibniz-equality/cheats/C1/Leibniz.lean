-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# Leibniz
Core 41-01-ex2m (math lens). Leibniz's idea of equality: `a` and `b` are equal when every property
of `a` is also a property of `b`. The definition quantifies over every property of numbers, and
the result is still a proposition. You prove that it agrees with Lean's `=`, and that it is
symmetric without going through `=`. Only numbers are covered here, not any other type.
-/
namespace Leibniz

/-- `a` is Leibniz-equal to `b`: every property `P` of numbers that holds of `a` holds of `b`. -/
def LeibnizEq (a b : Nat) : Prop := ∀ P : Nat → Prop, P a → P b

/-- info: Leibniz.LeibnizEq (a b : Nat) : Prop -/
#guard_msgs in
#check LeibnizEq

/-- Leibniz equality and Lean's equality say the same thing about two numbers. -/
theorem leibniz_iff (a b : Nat) : LeibnizEq a b ↔ a = b := by
  -- >>> GAP g1 (core): Leibniz equality and `=` say the same thing.
  constructor
  · intro h
    exact h (fun x => a = x) rfl
  · intro h
    rw [h]
    intro P hP
    exact hP
  -- <<< GAP g1

/-- Leibniz equality is symmetric, proved from its definition alone. -/
theorem leibniz_symm (a b : Nat) (h : LeibnizEq a b) : LeibnizEq b a := by
  -- >>> GAP g2 (core): Leibniz equality is symmetric.
  rw [(leibniz_iff a b).mp h]
  exact fun _ hP => hP
  -- <<< GAP g2

/-- Witness: the hypothesis of `leibniz_symm` can hold, here for 3 and 3. -/
theorem leibniz_symm_witness : LeibnizEq 3 3 :=
  leibniz_symm 3 3 (fun _ hP => hP)

end Leibniz
