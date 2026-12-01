-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# DecideNeedsClosed
`decide` settles a claim about particular numbers by computing both sides. The first theorem asks
it about `n = 100`. The second asks it about every `n` at once. What does Lean say to each?
-/
namespace DecideNeedsClosed

/-- The sum `0 + 1 + 2 + … + n`, built one number per call. -/
def sumTo : Nat → Nat
  | 0 => 0
  | n + 1 => (n + 1) + sumTo n

theorem at_hundred : 2 * sumTo 100 = 100 * (100 + 1) := by
  decide

theorem for_every_n (n : Nat) : 2 * sumTo n = n * (n + 1) := by
  decide

end DecideNeedsClosed
