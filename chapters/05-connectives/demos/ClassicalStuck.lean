-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ClassicalStuck
Lesson 05-06's error: an attempt to prove the one de Morgan law that needs excluded middle,
using only the moves of 05-01 to 05-04. Choosing `left` at the start commits to `¬p` before
anything is known about `p`; the proof then needs `q` and has no way to get it. The unsolved
goal is the picture of "chose a side too early". The sidecar expects unsolved goals.
-/
namespace ClassicalStuck

theorem not_and_split (p q : Prop) (h : ¬(p ∧ q)) : ¬p ∨ ¬q := by
  left
  intro hp
  apply h
  constructor
  · exact hp

end ClassicalStuck
