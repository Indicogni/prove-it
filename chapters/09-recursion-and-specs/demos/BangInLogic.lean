-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# BangInLogic
Run, `#[10, 20, 30][5]!` reports a panic and then gives a value (`demos/ArrayIndex.lean`). A
theorem about the same expression sees only the value. Which value does Lean prove it equals,
and does anything in the statement mention the panic?
-/
namespace BangInLogic

theorem bang_out_of_range : (#[10, 20, 30] : Array Nat)[5]! = 0 := by
  decide

end BangInLogic
