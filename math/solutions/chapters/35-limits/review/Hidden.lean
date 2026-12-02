-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace ThreeSum.Hidden
open ThreeSum

/-- A constant sequence tends to its value. -/
theorem const_tendsTo (x : ℝ) : TendsTo (fun _ => x) x := by
  intro ε hε
  refine ⟨0, fun n _ => ?_⟩
  rw [sub_self, abs_zero]
  exact hε

/-- Witness: the three hypotheses of `tendsTo_add3` can hold at once. -/
-- @lesson 35-02
theorem add3_witness : TendsTo (fun n => (fun _ => (1 : ℝ)) n + (fun _ => (2 : ℝ)) n + (fun _ => (3 : ℝ)) n) (1 + 2 + 3) :=
  tendsTo_add3 (const_tendsTo 1) (const_tendsTo 2) (const_tendsTo 3)

end ThreeSum.Hidden
