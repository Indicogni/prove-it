-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# GrindMissingHyp
Lesson 10-03. This time `grind` may use the definition of `clampBackoffMs`, but the claim has
lost its hypothesis `minMs ≤ maxMs`. `grind` splits the `if` and, in one branch, finds values
that break the claim. `#guard_msgs` pins the report; its last block names those values.
-/
namespace GrindMissingHyp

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
case grind.1
rawMs minMs maxMs : Nat
h : maxMs + 1 ≤ clampBackoffMs rawMs minMs maxMs
h_1 : rawMs + 1 ≤ minMs
⊢ False
[grind] Goal diagnostics
  [facts] Asserted facts
    [prop] maxMs + 1 ≤ clampBackoffMs rawMs minMs maxMs
    [prop] clampBackoffMs rawMs minMs maxMs =
          if rawMs + 1 ≤ minMs then minMs else if maxMs + 1 ≤ rawMs then maxMs else rawMs
    [prop] rawMs + 1 ≤ minMs
  [eqc] True propositions
    [prop] maxMs + 1 ≤ clampBackoffMs rawMs minMs maxMs
    [prop] rawMs + 1 ≤ minMs
  [eqc] Equivalence classes
    [eqc] {minMs, clampBackoffMs rawMs minMs maxMs}
      [eqc] {if rawMs + 1 ≤ minMs then minMs else if maxMs + 1 ≤ rawMs then maxMs else rawMs}
    [eqc] others
      [eqc] {↑minMs, ↑(clampBackoffMs rawMs minMs maxMs)}
  [cases] Case analyses
    [cases] [1/2]: if rawMs + 1 ≤ minMs then minMs else if maxMs + 1 ≤ rawMs then maxMs else rawMs
      [cases] source: E-matching `clampBackoffMs.eq_1`
  [ematch] E-matching patterns
    [thm] clampBackoffMs.eq_1: [clampBackoffMs #2 #1 #0]
  [cutsat] Assignment satisfying linear constraints
    [assign] rawMs := 0
    [assign] minMs := 1
    [assign] maxMs := 0
    [assign] clampBackoffMs rawMs minMs maxMs := 1
  [ring] Ring `Int`
    [basis] Basis
      [_] ↑(clampBackoffMs rawMs minMs maxMs) + -1 * ↑minMs = 0
[grind] Diagnostics
  [ematch] E-matching Diagnostics
    [thm] Theorem Instance Count
      [thm] clampBackoffMs.eq_1 ↦ 1
-/
#guard_msgs in
example (rawMs minMs maxMs : Nat) :
    clampBackoffMs rawMs minMs maxMs ≤ maxMs := by
  grind [clampBackoffMs]

end GrindMissingHyp
