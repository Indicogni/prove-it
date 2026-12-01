-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ZeroAddStuck
The tactic `rfl` on `0 + n = n`, for a variable `n`. What does Lean say it compared, and why
did the comparison fail?
-/
namespace ZeroAddStuck

example (n : Nat) : 0 + n = n := by rfl

end ZeroAddStuck
