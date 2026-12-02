-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Data.Set.Image
/-!
# CloseIsNotEqual
Read-the-state item 32-05-st. `demos/WithinOneAttempt.lean` holds a teammate's attempt to show that
"within one second" is an equivalence, stuck in one field. Here, prove the opposite: the relation is
not an equivalence. Timestamps are natural numbers of seconds.
-/
namespace CloseIsNotEqual

/-- Two timestamps, in seconds, are within one second of each other. -/
def WithinOne (a b : ℕ) : Prop := a ≤ b + 1 ∧ b ≤ a + 1

/-- Being within one second is not an equivalence relation. -/
theorem withinOne_not_equiv : ¬ Equivalence WithinOne := by
  -- >>> GAP g1 (read-state): assume it is one; use the field that fails on three numbers you pick.
  rintro ⟨-, -, htrans⟩
  have h02 : WithinOne 0 2 := htrans (y := 1) ⟨by omega, by omega⟩ ⟨by omega, by omega⟩
  unfold WithinOne at h02
  omega
  -- <<< GAP g1

end CloseIsNotEqual
