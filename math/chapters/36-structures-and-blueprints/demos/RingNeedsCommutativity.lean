-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Tactic.Ring
import Mathlib.Tactic.NoncommRing

/-!
# RingNeedsCommutativity
Lesson 36-02: `(a + b) * (a + b) = a * a + a * b + b * a + b * b` holds in every ring, even one
where `a * b` and `b * a` differ (square matrices are the usual example). `ring` is asked first,
then `noncomm_ring`. Which one closes it, and what does the other one say?
-/
namespace RingNeedsCommutativity

/-- error: `ring_nf` made no progress on the goal -/
#guard_msgs in
example {R : Type} [Ring R] (a b : R) :
    (a + b) * (a + b) = a * a + a * b + b * a + b * b := by
  ring

theorem square_of_sum {R : Type} [Ring R] (a b : R) :
    (a + b) * (a + b) = a * a + a * b + b * a + b * b := by
  noncomm_ring

/-- In a commutative ring the two middle terms merge, and `ring` closes the familiar form. -/
theorem square_of_sum_comm {R : Type} [CommRing R] (a b : R) :
    (a + b) * (a + b) = a * a + 2 * (a * b) + b * b := by
  ring

end RingNeedsCommutativity
