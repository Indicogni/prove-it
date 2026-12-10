-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ClockTick
Core 40-00-ex2. The hours on a clock face with twelve marks are the values of `Fin 12`, numbered
0 to 11 (0 is the top of the face). You write `tick`, which moves an hour one mark on, and prove
the locked theorems that pin down what it must do. Nothing here models time zones or a real clock.
-/
namespace ClockTick

/-- One hour later on the clock face: one mark on from `h`, and from 11 back to 0. -/
-- >>> GAP s1 (core): build the hour one mark on, as a number with its proof of range.
def tick (h : Fin 12) : Fin 12 :=
  ⟨(h.val + 1) % 12, Nat.mod_lt _ (by decide)⟩
-- <<< GAP s1

/-- The number inside `tick h` is one more than the number inside `h`, wrapped at 12. -/
theorem tick_val (h : Fin 12) : (tick h).val = (h.val + 1) % 12 := by
  -- >>> GAP g1 (core): read the number inside your pair.
  rfl
  -- <<< GAP g1

/-- One mark on from 3 is 4. -/
theorem tick_three : tick 3 = 4 := by
  -- >>> GAP g2 (core): both sides are closed terms.
  rfl
  -- <<< GAP g2

/-- One mark on from 11 is 0: the hand passes the top of the face. -/
theorem tick_eleven : tick 11 = 0 := by
  -- >>> GAP g3 (core): both sides are closed terms.
  rfl
  -- <<< GAP g3

/-- An earlier attempt, kept for comparison: it moved the hand twelve marks, a full turn. -/
def fullTurn (h : Fin 12) : Fin 12 :=
  ⟨(h.val + 12) % 12, Nat.mod_lt _ (by decide)⟩

/-- The statement that a function `f` on the clock face moves every hour somewhere else. -/
-- >>> GAP s2 (statement): `f` never leaves an hour where it was.
def MovesEveryHour (f : Fin 12 → Fin 12) : Prop :=
  ∀ h : Fin 12, f h ≠ h
-- <<< GAP s2

/-- One hour later is never the same hour. -/
theorem tick_ne : MovesEveryHour tick := by
  -- >>> GAP g4 (core): your statement, for your `tick`.
  intro h e
  have hv : (tick h).val = h.val := congrArg Fin.val e
  rw [tick_val] at hv
  omega
  -- <<< GAP g4

/-- Kill: a full turn leaves every hour where it was. -/
theorem kills_fullTurn : ¬ MovesEveryHour fullTurn := by
  -- >>> GAP g5 (core): one hour is enough.
  intro hm
  exact hm 0 rfl
  -- <<< GAP g5

end ClockTick
