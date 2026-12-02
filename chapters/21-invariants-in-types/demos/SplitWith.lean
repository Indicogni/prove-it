-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# SplitWith
Lesson 21-04. `{ s with canary := … }` copies every field of `s` that it does not name, the proof
field `total` included. Does the old proof fit the new numbers?
-/
namespace SplitWith

/-- A traffic split between the stable and the canary version, in basis points. -/
structure Split where
  stable : Nat
  canary : Nat
  total : stable + canary = 10000

/--
error: Type mismatch
  s.total
has type
  s.stable + s.canary = 10000
but is expected to have type
  s.stable + (s.canary + d) = 10000
-/
#guard_msgs in
def Split.bump (s : Split) (d : Nat) : Split := { s with canary := s.canary + d }

end SplitWith
