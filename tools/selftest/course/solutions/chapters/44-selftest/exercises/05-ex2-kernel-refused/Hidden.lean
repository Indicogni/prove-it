-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace Close.Hidden

-- @lesson 44-05
theorem hidden_close (n : Nat) : n = n → True := by
  close_true

end Close.Hidden
