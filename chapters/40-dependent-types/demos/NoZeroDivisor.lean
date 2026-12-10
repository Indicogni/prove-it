-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# NoZeroDivisor
Lesson 40-00's error. A value of `{d : Nat // 0 < d}` needs a number and a proof about that
number. Here the number is `0` and the proof is left to `decide`. Which line does Lean underline,
and what does it say about the proposition it was given?
-/
namespace NoZeroDivisor

/-- A divisor for a remainder: it must be positive. -/
def zeroDivisor : {d : Nat // 0 < d} := ⟨0, by decide⟩

end NoZeroDivisor
