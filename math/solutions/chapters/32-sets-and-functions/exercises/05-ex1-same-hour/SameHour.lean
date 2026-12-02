-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Data.Set.Image
/-!
# SameHour
Warm-up for lesson 32-05. A worked proof that "same remainder" is an equivalence is supplied as a
model; adapt it to log timestamps grouped by the hour, then check the grouping on two pairs of
timestamps. Timestamps are natural numbers of seconds; nothing here models clocks or time zones.
-/
namespace SameHour

/-- Two naturals are related when they leave the same remainder on division by `n`. -/
def sameRem (n a b : ℕ) : Prop := a % n = b % n

/-- A model to adapt: having the same remainder is reflexive, symmetric and transitive. -/
theorem sameRem_equiv (n : ℕ) : Equivalence (sameRem n) :=
  ⟨fun _ => rfl, fun h => h.symm, fun h₁ h₂ => h₁.trans h₂⟩

/-- Two timestamps, in seconds, fall in the same hour when some hour `h` holds both: integer
division by 3600 sends each of them to `h`. -/
def sameHour (a b : ℕ) : Prop := ∃ h, a / 3600 = h ∧ b / 3600 = h

/-- Falling in the same hour is an equivalence. -/
theorem sameHour_equiv : Equivalence sameHour := by
  -- >>> GAP g1 (warm-up): adapt the model; each field now builds or takes apart an hour h.
  constructor
  · intro a
    exact ⟨a / 3600, rfl, rfl⟩
  · rintro a b ⟨h, ha, hb⟩
    exact ⟨h, hb, ha⟩
  · rintro a b c ⟨h, ha, hb⟩ ⟨k, hb', hc⟩
    exact ⟨h, ha, by omega⟩
  -- <<< GAP g1

/-- 3600 and 7199 fall in the same hour; 3599 and 3600 do not. -/
theorem sameHour_example : sameHour 3600 7199 ∧ ¬ sameHour 3599 3600 := by
  -- >>> GAP g2 (warm-up): name the hour for the first half; take the second half's hour apart.
  constructor
  · exact ⟨1, by decide, by decide⟩
  · rintro ⟨h, h1, h2⟩
    omega
  -- <<< GAP g2

end SameHour
