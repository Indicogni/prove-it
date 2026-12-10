-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace Monus.Hidden

-- @lesson 43-02
/-- A chain groups to the left: `(10 -. 4) -. 3`. -/
theorem chain_groups_left : 10 -. 4 -. 3 = 3 := by
  decide

-- @lesson 43-02
/-- `+` waits for the monus on its left, as it does for `-`. -/
theorem plus_after : 10 -. 4 + 1 = 7 := by
  decide

-- @lesson 43-02
/-- A monus waits for the `+` on its left: `(1 + 3) -. 4`, not `1 + (3 -. 4)`. -/
theorem plus_before : 1 + 3 -. 4 = 0 := by
  decide

-- @lesson 43-02
/-- `*` takes its arguments first: `10 -. (3 * 2)`. -/
theorem times_inside : 10 -. 3 * 2 = 4 := by
  decide

end Monus.Hidden
