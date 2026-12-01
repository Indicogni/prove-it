-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# GrindNextBlackBox
Read-the-state item 10-03-st. The lower bound of the next delay, with `hValid : minMs ≤ maxMs`.
`grind` is told the definition of the clamp, and nothing else. It fails. `#guard_msgs` pins the
report; are the values in its last block real inputs?
-/
namespace GrindNextBlackBox

/-- Clamp a raw retry delay, in milliseconds, into the range from `minMs` to `maxMs`. -/
def clampBackoffMs (rawMs minMs maxMs : Nat) : Nat :=
  if rawMs < minMs then
    minMs
  else if maxMs < rawMs then
    maxMs
  else
    rawMs

/-- The next delay: double the previous one, add 10 ms, and clamp. -/
def nextBackoffMs (prevMs minMs maxMs : Nat) : Nat :=
  clampBackoffMs (prevMs * 2 + 10) minMs maxMs

/--
error: `grind` failed
case grind
prevMs minMs maxMs : Nat
hValid : minMs ≤ maxMs
h : nextBackoffMs prevMs minMs maxMs + 1 ≤ minMs
⊢ False
[grind] Goal diagnostics
  [facts] Asserted facts
    [prop] minMs ≤ maxMs
    [prop] nextBackoffMs prevMs minMs maxMs + 1 ≤ minMs
  [eqc] True propositions
    [prop] minMs ≤ maxMs
    [prop] nextBackoffMs prevMs minMs maxMs + 1 ≤ minMs
  [ematch] E-matching patterns
    [thm] clampBackoffMs.eq_1: [clampBackoffMs #2 #1 #0]
  [cutsat] Assignment satisfying linear constraints
    [assign] prevMs := 2
    [assign] minMs := 1
    [assign] maxMs := 1
    [assign] nextBackoffMs prevMs minMs maxMs := 0
-/
#guard_msgs in
example (prevMs minMs maxMs : Nat) (hValid : minMs ≤ maxMs) :
    minMs ≤ nextBackoffMs prevMs minMs maxMs := by
  grind [clampBackoffMs]

end GrindNextBlackBox
