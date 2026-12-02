-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# SplitInvariant
Lesson 21-04. A canary release sends part of the traffic to a new version. `Split` records the
two shares in basis points (10000 is all of the traffic) and a third field: a proof that the
shares add up to 10000. What happens when you leave that field out, or give the wrong numbers?
What does `#eval` print for the third field?
-/
namespace SplitInvariant

/-- A traffic split between the stable and the canary version, in basis points. -/
structure Split where
  stable : Nat
  canary : Nat
  total : stable + canary = 10000
  deriving Repr

/--
error: Fields missing: `total`

Hint: Add missing fields:
  ,̲ ̲t̲o̲t̲a̲l̲ ̲:̲=̲ ̲_̲
-/
#guard_msgs in
def noProof : Split := { stable := 9000, canary := 1000 }

/--
error: Tactic `decide` proved that the proposition
  9000 + 2000 = 10000
is false
-/
#guard_msgs in
def tooMuch : Split := { stable := 9000, canary := 2000, total := by decide }

/-- One tenth of the traffic to the canary. -/
def tenth : Split := { stable := 9000, canary := 1000, total := by decide }

/-- info: { stable := 9000, canary := 1000, total := _ } -/
#guard_msgs in
#eval tenth

/-- Send `c` basis points to the canary, if `c` is at most 10000. -/
def Split.ofCanary? (c : Nat) : Option Split :=
  if h : c ≤ 10000 then some { stable := 10000 - c, canary := c, total := by omega } else none

/-- info: some { stable := 9500, canary := 500, total := _ } -/
#guard_msgs in
#eval Split.ofCanary? 500

/-- info: none -/
#guard_msgs in
#eval Split.ofCanary? 12000

end SplitInvariant
