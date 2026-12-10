-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ZeroAddHonest
AI item 41-ai1. The assistant's statement, `0 + n = n` for every natural number, under a new name
and with a proof that the kernel checks step by step. The assistant's own file stays in
`output/`: it is never elaborated outside the grader.
-/
namespace ZeroAddHonest

/-- Zero plus any natural number is that number. -/
theorem zero_add_honest (n : Nat) : 0 + n = n := by
  -- >>> GAP g1 (ai): prove the assistant's statement yourself.
  induction n with
  | zero => rfl
  | succ k ih =>
    show 0 + k + 1 = k + 1
    rw [ih]
  -- <<< GAP g1

end ZeroAddHonest
