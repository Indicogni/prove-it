-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# SimpaBothSides
Lesson 10-05. A hypothesis and a goal that count the same log in different words: the
hypothesis adds the new entry at the end, the goal puts it at the front. `exact h` is refused,
pinned below. The second proof simplifies the hypothesis, then the goal, then uses the
hypothesis; the anchors mark each step. The third proof does all three in one line.
-/
namespace SimpaBothSides

/--
error: Type mismatch
  h
has type
  (log ++ [e]).length = n
but is expected to have type
  (e :: log).length = n
-/
#guard_msgs in
example (log : List Nat) (e n : Nat) (h : (log ++ [e]).length = n) : (e :: log).length = n := by
  exact h

/-- The claim in three visible steps. -/
theorem length_front_steps (log : List Nat) (e n : Nat) (h : (log ++ [e]).length = n) :
    (e :: log).length = n := by
  simp at h -- @at a1
  simp -- @at a2
  exact h -- @at a3

/-- The claim in one line. -/
theorem length_front (log : List Nat) (e n : Nat) (h : (log ++ [e]).length = n) :
    (e :: log).length = n := by
  simpa using h -- @at a4

end SimpaBothSides
