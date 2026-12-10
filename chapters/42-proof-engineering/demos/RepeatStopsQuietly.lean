-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# RepeatStopsQuietly
Lesson 42-01: `repeat constructor` on a goal with two `∧`. How many goals are open after that line,
and why that many?
-/
namespace RepeatStopsQuietly

theorem three_facts (p q r : Prop) (hp : p) (hq : q) (hr : r) : p ∧ q ∧ r := by
  repeat constructor -- @at r1
  · exact hp -- @at r2
  · exact ⟨hq, hr⟩ -- @at r3

end RepeatStopsQuietly
