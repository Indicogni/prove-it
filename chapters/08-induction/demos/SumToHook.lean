-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- @readonly
/-!
# SumToHook
The chapter 08 hook. `sumTo n` adds the numbers from 1 up to `n`, one number per call. The
`#guard` line tests the claim `2 * sumTo n = n * (n + 1)` on the first thousand numbers, and every
test passes. Is the claim true for every `n`? What would it take to know? Read-only, because
`List.range` and `List.all` are not part of the course; the chapter README and `:::preview` folds
show this file.
-/
namespace SumToHook

/-- The sum `0 + 1 + 2 + … + n`, built one number per call. -/
def sumTo : Nat → Nat
  | 0 => 0
  | n + 1 => (n + 1) + sumTo n

#guard (List.range 1000).all (fun n => 2 * sumTo n == n * (n + 1))

/-- info: 55 -/
#guard_msgs in
#eval sumTo 10

end SumToHook
