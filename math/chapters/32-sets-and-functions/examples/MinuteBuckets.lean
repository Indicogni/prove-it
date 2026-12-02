-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Data.Set.Image
/-!
# MinuteBuckets
Lesson 32-05, code lens: log timestamps in seconds, grouped into one bucket per minute. Two
timestamps are related when they fall in the same minute. Is that relation an equivalence:
reflexive, symmetric and transitive? Timestamps are natural numbers of seconds; time zones, leap
seconds and clocks that disagree are left out.
-/
namespace MinuteBuckets

/-- Two timestamps, in seconds, fall in the same minute when integer division by 60 agrees. -/
def sameMinute (a b : ℕ) : Prop := a / 60 = b / 60

/-- Falling in the same minute is reflexive, symmetric and transitive. Which field needs the
hypotheses, and which needs none? -/
theorem sameMinute_equiv : Equivalence sameMinute := by
  constructor -- @at m1 -- @safe
  · intro a -- @at m2 -- @safe
    rfl -- @at m3
  · intro a b h -- @at m4 -- @safe
    exact h.symm -- @at m5
  · intro a b c h₁ h₂ -- @at m6 -- @safe
    unfold sameMinute at * -- @at m7
    rw [h₁] -- @at m8
    exact h₂ -- @at m9

end MinuteBuckets
