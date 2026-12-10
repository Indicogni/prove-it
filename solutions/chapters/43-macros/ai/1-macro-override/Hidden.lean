-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace RemContract.Hidden

-- @lesson 43-05
/-- `rem_add` applies: its hypotheses can be met. -/
theorem rem_add_witness : (10 + 35) % 5 = 0 := rem_add 10 35 (by decide) (by decide)

end RemContract.Hidden
