-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# OmegaHook
The chapter's hook. The same arithmetic tactic is asked the same question twice: subtract one
from a natural number, add one back, and you are where you started. The first time it gives up;
the second time, with one hypothesis more, it succeeds. The sidecar expects the first failure.
-/
namespace OmegaHook

/-- Take one away, put one back. -/
theorem sub_add_one (x : Nat) : x - 1 + 1 = x := by
  omega

/-- The same claim, for an `x` that is greater than 0. -/
theorem sub_add_one_of_pos (x : Nat) (h : 0 < x) : x - 1 + 1 = x := by
  omega

end OmegaHook
