-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# FenceNameOutOfScope
`rw [Nat.zero_add]` found no `0 + ?n` in `(fun x => 0 + x) = fun x => x` (`BinderFence.lean`).
So this proof tells `rw` which number to use: `Nat.zero_add x`, with the `x` that the goal shows.
What does Lean answer?
-/
namespace FenceNameOutOfScope

example : (fun x : Nat => 0 + x) = (fun x => x) := by
  rw [Nat.zero_add x]

end FenceNameOutOfScope
