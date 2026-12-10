-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# Minimal
Selftest item whose goal is an error (shaped like 42-05-ex1 and rep 12): the learner writes
`twice`, and the supplied `example` must fail with `omega`'s message. The hidden checks still hold
`twice` to what it computes (open-drills-engine-requests §6).
-/
namespace Minimal

-- >>> GAP s1 (warm-up): `twice n` is `n` added to itself.
def twice (n : Nat) : Nat :=
  sorry -- GAP
-- <<< GAP s1

example (n : Nat) : twice n = 2 * n + 1 := by
  unfold twice
  omega

end Minimal
