-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# DeadEnd
The dead end that figure I12 draws as a dashed card (lesson 05-02). After `rcases`, the first case has `hp : p`
and must show `q ∨ p`. Choosing `left` leaves the goal `q` with nothing that proves it: a
CHOICE step that made the goal unprovable. The `sorry` marks where the proof cannot continue;
the generated state at `s3` is the picture. The sidecar expects that `sorry`.
-/
namespace DeadEnd

theorem or_swap (p q : Prop) : p ∨ q → q ∨ p := by
  intro h -- @at s1 -- @safe
  rcases h with hp | hq -- @at s2 -- @safe
  · left -- @at s3 -- @choice
    sorry
  · left -- @at s4 -- @choice
    exact hq -- @at s5 -- @safe

end DeadEnd
