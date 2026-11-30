-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ZeroAddStuck
`0 + n` does not compute when `n` is a variable: `rfl` has nothing to unfold. Kept for its error
message, which the Evaluation Stepper shows at the end of its stuck trace. Fixture for the site
generator.
-/
namespace ZeroAddStuck

example (n : Nat) : 0 + n = n := by rfl

end ZeroAddStuck
