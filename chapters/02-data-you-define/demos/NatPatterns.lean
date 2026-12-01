-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# NatPatterns
`k + 1` in a pattern. A `match` on a natural number has a row for `0` and a row for `k + 1`. Which
numbers does the second row fit, and what is `k`?
-/
namespace NatPatterns

/-- The number before `n`, or `none` for zero. -/
def before (n : Nat) : Option Nat :=
  match n with
  | 0 => none
  | k + 1 => some k

/-- info: some 4 -/
#guard_msgs in
#eval before 5

/-- info: none -/
#guard_msgs in
#eval before 0

-- `k + 1` is the successor of `k`: in a pattern it is the constructor `Nat.succ`.
example (k : Nat) : k + 1 = Nat.succ k := rfl

end NatPatterns
