-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace BoundsTactic.Hidden

-- @lesson 43-03
/-- The tactic still works on a fact about the clamp that the file does not state. -/
theorem clamp_clamp (lo hi x : Int) (h : lo ≤ hi) :
    clamp lo hi (clamp lo hi x) = clamp lo hi x := by
  bounds

-- @lesson 43-05
/-- `clamp_le_hi` applies: its hypothesis can be met. -/
theorem clamp_le_hi_witness : clamp 0 10 20 ≤ 10 := clamp_le_hi 0 10 20 (by decide)

-- @lesson 43-05
/-- `lo_le_clamp` applies: its hypothesis can be met. -/
theorem lo_le_clamp_witness : 0 ≤ clamp 0 10 (-5) := lo_le_clamp 0 10 (-5) (by decide)

-- @lesson 43-05
/-- `clamp_of_mem` applies: its hypotheses can be met. -/
theorem clamp_of_mem_witness : clamp 0 10 3 = 3 := clamp_of_mem 0 10 3 (by decide) (by decide)

-- @lesson 43-05
/-- `clamp_mono` applies: its hypotheses can be met. -/
theorem clamp_mono_witness : clamp 0 10 (-4) ≤ clamp 0 10 12 :=
  clamp_mono 0 10 (-4) 12 (by decide) (by decide)

-- @lesson 43-05
/-- `level_le_hi` applies: its hypotheses can be met. -/
theorem level_le_hi_witness : level 0 10 3 [5, 9, -2] ≤ 10 :=
  level_le_hi 0 10 (by decide) 3 (by decide) [5, 9, -2]

-- @lesson 43-05
/-- `clamp_add_le` applies: its hypotheses can be met. -/
theorem clamp_add_le_witness : clamp 0 10 4 ≤ clamp 0 10 (4 + 3) :=
  clamp_add_le 0 10 4 3 (by decide) (by decide)

end BoundsTactic.Hidden
