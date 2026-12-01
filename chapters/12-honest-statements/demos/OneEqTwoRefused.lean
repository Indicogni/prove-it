-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# OneEqTwoRefused
The hook's statement `1 = 2` again, this time with no declared principle to lean on: the proof
asks `decide` to check it. What does Lean say, and where?
-/
namespace OneEqTwoRefused

theorem one_eq_two : 1 = 2 := by
  decide

end OneEqTwoRefused
