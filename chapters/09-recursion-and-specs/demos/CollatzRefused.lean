-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# CollatzRefused
The chapter hook. Count the steps from `n` down to 1: halve an even number, send an odd number
`n` to `3 * n + 1`. Every start anyone has tried reaches 1. Does Lean accept the definition, and
if not, what does it ask for?
-/
namespace CollatzRefused

/-- The number of steps from `n` to 1, if the walk reaches 1. -/
def collatz (n : Nat) : Nat :=
  if n ≤ 1 then 0
  else if n % 2 = 0 then 1 + collatz (n / 2)
  else 1 + collatz (3 * n + 1)

end CollatzRefused
