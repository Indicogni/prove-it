-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# GrindLowerNoHyp
Read-the-state item 10-03-st. `grind` is told the definition of the clamp and asked for its
lower bound, `minMs ≤ clampBackoffMs rawMs minMs maxMs`, with no hypothesis about `minMs` and
`maxMs`. It fails. `#guard_msgs` pins the report; are the values in its last block real inputs?
-/
namespace GrindLowerNoHyp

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
case grind.2.1
rawMs minMs maxMs : Nat
h : clampBackoffMs rawMs minMs maxMs + 1 ≤ minMs
h_1 : ¬rawMs + 1 ≤ minMs
h_2 : maxMs + 1 ≤ rawMs
⊢ False
[grind] Goal diagnostics
  [facts] Asserted facts
    [prop] clampBackoffMs rawMs minMs maxMs + 1 ≤ minMs
    [prop] clampBackoffMs rawMs minMs maxMs =
          if rawMs + 1 ≤ minMs then minMs else if maxMs + 1 ≤ rawMs then maxMs else rawMs
    [prop] ¬rawMs + 1 ≤ minMs
    [prop] maxMs + 1 ≤ rawMs
  [eqc] True propositions
    [prop] clampBackoffMs rawMs minMs maxMs + 1 ≤ minMs
    [prop] maxMs + 1 ≤ rawMs
  [eqc] False propositions
    [prop] rawMs + 1 ≤ minMs
  [eqc] Equivalence classes
    [eqc] {maxMs, clampBackoffMs rawMs minMs maxMs}
      [eqc] {if rawMs + 1 ≤ minMs then minMs else if maxMs + 1 ≤ rawMs then maxMs else rawMs,
          if maxMs + 1 ≤ rawMs then maxMs else rawMs}
    [eqc] {clampBackoffMs rawMs minMs maxMs + 1, maxMs + 1}
    [eqc] others
      [eqc] {↑maxMs, ↑(clampBackoffMs rawMs minMs maxMs)}
  [cases] Case analyses
    [cases] [2/2]: if rawMs + 1 ≤ minMs then minMs else if maxMs + 1 ≤ rawMs then maxMs else rawMs
      [cases] source: E-matching `clampBackoffMs.eq_1`
    [cases] [1/2]: if maxMs + 1 ≤ rawMs then maxMs else rawMs
      [cases] source: E-matching `clampBackoffMs.eq_1`
  [ematch] E-matching patterns
    [thm] clampBackoffMs.eq_1: [clampBackoffMs #2 #1 #0]
  [cutsat] Assignment satisfying linear constraints
    [assign] rawMs := 1
    [assign] minMs := 1
    [assign] maxMs := 0
    [assign] clampBackoffMs rawMs minMs maxMs := 0
  [ring] Ring `Int`
    [basis] Basis
      [_] ↑(clampBackoffMs rawMs minMs maxMs) + -1 * ↑maxMs = 0
[grind] Diagnostics
  [ematch] E-matching Diagnostics
    [thm] Theorem Instance Count
      [thm] clampBackoffMs.eq_1 ↦ 1
-/
#guard_msgs in
example (rawMs minMs maxMs : Nat) : minMs ≤ clampBackoffMs rawMs minMs maxMs := by
  grind [clampBackoffMs]

end GrindLowerNoHyp
