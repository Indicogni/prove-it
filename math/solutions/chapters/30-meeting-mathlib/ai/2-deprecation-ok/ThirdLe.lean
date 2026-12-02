-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# ThirdLe
AI item 30-ai2. The statement an assistant was asked to prove: a nonnegative real number is at
least its third. Its one-line proof is in `output/Proof.lean.txt`. Gather the evidence on that
proof first; then write the proof here with the lemma's current name.
-/
namespace ThirdLe

/-- A nonnegative real number is at least its third. -/
theorem third_le (x : ℝ) (hx : 0 ≤ x) : x / 3 ≤ x := by
  -- >>> GAP g1 (ai): the same proof, with the name this pin recommends.
  exact div_nat_le_self_of_nonneg hx 3
  -- <<< GAP g1

/-- Witness: `third_le` at `x := 2`, where `0 ≤ 2` holds, so its hypothesis can hold. -/
theorem third_le_witness : (2 : ℝ) / 3 ≤ 2 :=
  third_le 2 zero_le_two

end ThirdLe
