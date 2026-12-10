-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ClockFace
Lesson 40-00. The hours on a clock face with twelve marks, numbered 0 to 11 (0 is the top of the
face). An hour is a value of `Fin 12`, a number with a proof that it is below 12. `opposite` gives
the hour across the face. Does it ever leave the face, and what happens when you apply it twice?
Nothing here models time zones or a real clock.
-/
namespace ClockFace

/-- The hour across the face from `h`: six marks further on, wrapping past 11 back to 0. -/
def opposite (h : Fin 12) : Fin 12 :=
  ⟨(h.val + 6) % 12, Nat.mod_lt _ (by decide)⟩

#eval opposite 3 -- @at three

#eval opposite 9 -- @at nine

/-- Across the face and back again: the same mark. Where does the fact that `h` is below 12 come
from? -/
theorem opposite_opposite (h : Fin 12) : (opposite (opposite h)).val = h.val := by
  show ((h.val + 6) % 12 + 6) % 12 = h.val -- @at c1
  omega -- @at c2

end ClockFace
