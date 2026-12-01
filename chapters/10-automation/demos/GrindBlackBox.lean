-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# GrindBlackBox
Lesson 10-03's failure. `grind` is asked for the upper bound of `clampBackoffMs` without being
told what `clampBackoffMs` computes. To `grind` the name is an unknown function, so it looks
for values that break the claim and finds some. `#guard_msgs` pins the report: the goal it
reached, the facts it used, and the values it found.
-/
namespace GrindBlackBox

/-- Clamp a raw retry delay, in milliseconds, into the range from `minMs` to `maxMs`. -/
def clampBackoffMs (rawMs minMs maxMs : Nat) : Nat :=
  if rawMs < minMs then
    minMs
  else if maxMs < rawMs then
    maxMs
  else
    rawMs

/--
error: `grind` failed
case grind
rawMs minMs maxMs : Nat
hValid : minMs ≤ maxMs
h : maxMs + 1 ≤ clampBackoffMs rawMs minMs maxMs
⊢ False
[grind] Goal diagnostics
  [facts] Asserted facts
    [prop] minMs ≤ maxMs
    [prop] maxMs + 1 ≤ clampBackoffMs rawMs minMs maxMs
  [eqc] True propositions
    [prop] minMs ≤ maxMs
    [prop] maxMs + 1 ≤ clampBackoffMs rawMs minMs maxMs
  [cutsat] Assignment satisfying linear constraints
    [assign] rawMs := 2
    [assign] minMs := 0
    [assign] maxMs := 0
    [assign] clampBackoffMs rawMs minMs maxMs := 1
-/
#guard_msgs in
example (rawMs minMs maxMs : Nat) (hValid : minMs ≤ maxMs) :
    clampBackoffMs rawMs minMs maxMs ≤ maxMs := by
  grind

end GrindBlackBox
