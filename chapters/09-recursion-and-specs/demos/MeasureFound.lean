-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# MeasureFound
`sumFrom i n` adds `i`, `i + 1`, … up to `n - 1`. No argument gets smaller: `i` grows and `n`
stays. Lean accepts the definition anyway. `termination_by?` asks Lean which measure it used.
-/
namespace MeasureFound

-- `sumFrom i n` is `i + (i + 1) + … + (n - 1)`, or 0 when `i` is at least `n`.
/--
info: Try this:
  [apply] termination_by n - i
-/
#guard_msgs in
def sumFrom (i n : Nat) : Nat :=
  if i < n then i + sumFrom (i + 1) n else 0
termination_by?

#guard sumFrom 0 5 == 10
#guard sumFrom 3 3 == 0

end MeasureFound
