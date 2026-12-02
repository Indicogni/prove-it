-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Tactic.Common
import Mathlib.Tactic.Linarith
import Mathlib.Basic.Real.Basic
/-!
# Squeeze
Read-the-state item for lesson 32-04. `demos/SqueezeAttempt.lean` tries this statement, picks a
witness and gets stuck. Here you prove the same statement. Real numbers only.
-/
namespace Squeeze

/-- If `y` is at most `x + ε` for every positive `ε`, then `y` is at most `x`. -/
theorem ge_of_forall (x y : ℝ) (h : ∀ ε > 0, y ≤ x + ε) : y ≤ x := by
  -- >>> GAP g1 (read-state): turn the statement around, then pick an ε that leaves room.
  contrapose! h
  exact ⟨(y - x) / 2, by linarith, by linarith⟩
  -- <<< GAP g1

/-- Witness: `ge_of_forall` applied at `x := 3` and `y := 3`. -/
theorem ge_of_forall_witness : (3 : ℝ) ≤ 3 :=
  ge_of_forall 3 3 (fun ε hε => by linarith)

end Squeeze
