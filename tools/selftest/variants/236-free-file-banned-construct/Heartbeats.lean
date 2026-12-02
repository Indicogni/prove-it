-- SPDX-License-Identifier: MIT
/-! A file that switches the time limit off. -/
set_option maxHeartbeats 0 in
theorem two : 1 + 1 = 2 := rfl
