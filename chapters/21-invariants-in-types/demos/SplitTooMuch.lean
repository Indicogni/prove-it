-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# SplitTooMuch
Lesson 21-04. A release script builds a canary split by hand and asks `decide` for the proof
field. Read the message: what did `decide` check, and where in the file is the real mistake?
-/
namespace SplitTooMuch

/-- A traffic split between the stable and the canary version, in basis points. -/
structure Split where
  stable : Nat
  canary : Nat
  total : stable + canary = 10000

/-- One fifth of the traffic to the canary, as the release ticket asks. -/
def fifth : Split := { stable := 9000, canary := 2000, total := by decide }

end SplitTooMuch
