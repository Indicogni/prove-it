-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# SameSlot
Lesson 21-03, the lab model. Two slots of the edge service's ring buffer have the same number.
Are they the same slot, and which first move proves it? `h` is about their numbers; the goal is
about the slots themselves. Nothing here models what the slots hold.
-/
namespace SameSlot

/-- Two slots `a` and `b` of a ring buffer with `cap` slots, and a proof that their numbers are
equal. The goal says the slots are equal. Which tactics see that the two statements say the same
thing? -/
theorem same_slot (cap : Nat) (a b : Fin cap) (h : (a : Nat) = (b : Nat)) : a = b := by
  exact Fin.ext h -- @at p1

end SameSlot
