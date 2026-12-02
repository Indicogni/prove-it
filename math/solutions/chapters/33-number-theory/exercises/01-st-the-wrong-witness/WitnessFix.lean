-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Tactic.Ring
/-!
# WitnessFix
Read-the-state item 33-01-st. `demos/WrongWitnessAttempt.lean` holds a teammate's proof that `a`
divides `b + a` when `a` divides `b`, which stops at a `sorry`. The first step of their proof is
supplied here unchanged; finish the proof with a witness that works. Natural numbers only.
-/
namespace WitnessFix

/-- If `a` divides `b`, then `a` divides `b + a`. -/
theorem dvd_add_self_of_dvd (a b : ℕ) (h : a ∣ b) : a ∣ b + a := by
  obtain ⟨c, hc⟩ := h
  -- >>> GAP g1 (read-state): give the witness that works, then prove the equation it leaves.
  use c + 1
  rw [hc]
  ring
  -- <<< GAP g1

/-- `dvd_add_self_of_dvd` applied to `59 ∣ 30031`, whose witness is 509. -/
theorem dvd_add_self_of_dvd_witness : 59 ∣ 30031 + 59 :=
  dvd_add_self_of_dvd 59 30031 ⟨509, rfl⟩

end WitnessFix
