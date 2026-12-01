-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# GrindAnnotated
Lesson 10-03. Three ways to tell `grind` what `clampBackoffMs` computes, each of which closes
the bounds that `GrindBlackBox.lean` could not: name the definition in the call, tag the
definition with `@[grind]`, or prove a lemma about it once and tag the lemma. Every theorem
passes.
-/
namespace GrindAnnotated

/-- Clamp a raw retry delay, in milliseconds, into the range from `minMs` to `maxMs`. -/
@[grind] def clampBackoffMs (rawMs minMs maxMs : Nat) : Nat :=
  if rawMs < minMs then
    minMs
  else if maxMs < rawMs then
    maxMs
  else
    rawMs

/-- The next delay: double the previous one, add 10 ms, and clamp. -/
def nextBackoffMs (prevMs minMs maxMs : Nat) : Nat :=
  clampBackoffMs (prevMs * 2 + 10) minMs maxMs

/-- The definition carries `@[grind]`, so a bare `grind` may unfold it. -/
theorem clampBackoffMs_in_bounds (rawMs minMs maxMs : Nat) (hValid : minMs ≤ maxMs) :
    minMs ≤ clampBackoffMs rawMs minMs maxMs ∧ clampBackoffMs rawMs minMs maxMs ≤ maxMs := by
  grind

/-- `nextBackoffMs` carries no tag, so the call names it. -/
theorem nextBackoffMs_le_max (prevMs minMs maxMs : Nat) (hValid : minMs ≤ maxMs) :
    nextBackoffMs prevMs minMs maxMs ≤ maxMs := by
  grind [nextBackoffMs]

end GrindAnnotated
