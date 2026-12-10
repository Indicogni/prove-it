-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace Both.Hidden

-- @lesson 43-03
theorem hidden_both (a b : Nat) (ha : a = 1) (hb : b = 2) : a = 1 ∧ b = 2 := by
  both

-- @lesson 43-03
theorem hidden_refuse (h : False) : False := by
  fail_if_success both
  exact h

end Both.Hidden
