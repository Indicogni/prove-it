-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# CanarySplit
Lesson 21-04. The edge service runs a canary release: a small share of the traffic goes to a new
version of the application, the rest to the stable one. `Split` stores both shares in basis points
(10000 is all of the traffic) and a proof that they add up to 10000. Two theorems use that proof
field. The file models the numbers only, not the router that sends requests by them.
-/
namespace CanarySplit

/-- A traffic split between the stable and the canary version of the application, in basis points
(1 basis point is a hundredth of a percent, so 10000 is all of the traffic). The field `total` is
a proof that the two shares add up to all of the traffic. It says nothing about how a router turns
basis points into requests. -/
structure Split where
  stable : Nat
  canary : Nat
  total : stable + canary = 10000
  deriving Repr

/-- The smart constructor: send `c` basis points to the canary when `c` is at most 10000, and
refuse otherwise. It models the check a release script makes on the number it was given. -/
def Split.ofCanary? (c : Nat) : Option Split :=
  if h : c ≤ 10000 then some { stable := 10000 - c, canary := c, total := by omega } else none

/-- Roll the release back: all of the traffic to the stable version. A new value needs a new
proof, even when its numbers are fixed. -/
def Split.rollback : Split := { stable := 10000, canary := 0, total := by decide }

/-- Every split sends at most all of the traffic to the canary. The goal mentions only
`s.canary`: where does a bound on it come from, and which line brings it into the context? -/
theorem canary_le (s : Split) : s.canary ≤ 10000 := by
  have := s.total -- @at c1
  omega -- @at c2

/-- A split that the smart constructor returned sends exactly the requested share to the canary.
What does `h` say after the `if` is split, in each case? -/
theorem ofCanary_canary (c : Nat) (s : Split) (h : Split.ofCanary? c = some s) :
    s.canary = c := by
  unfold Split.ofCanary? at h -- @at o1
  split at h -- @at o2
  · simp at h -- @at o3
    subst h -- @at o4
    rfl -- @at o5
  · contradiction -- @at o6

end CanarySplit
