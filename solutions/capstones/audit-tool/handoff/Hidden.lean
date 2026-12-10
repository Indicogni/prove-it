-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace WindowFix.Hidden
open WindowFix

-- @lesson 12-02
/-- Witness: the hypotheses of `inWindow_mono` hold together (a window of 5 ticks from tick 10
holds tick 13, and 5 ≤ 8), and the theorem then gives the longer window. -/
theorem mono_witness : inWindow 10 8 13 = true :=
  inWindow_mono 10 5 8 13 (by decide) (by decide)

-- @lesson 12-02
/-- Witness: the hypothesis of `before_not_inWindow` holds for the empty window (tick 7 before
tick 10), where the contract's draft asked for `0 < len`. -/
theorem before_witness : inWindow 10 0 7 = false :=
  before_not_inWindow 10 0 7 (by decide)

end WindowFix.Hidden
