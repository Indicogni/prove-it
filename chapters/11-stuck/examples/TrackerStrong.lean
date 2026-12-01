-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# TrackerStrong
Lesson 11-05: the tracker of `TrackerStuck`, with a stronger claim proved first: every request
submitted is either completed or still in flight. Why does this claim survive the completion
step when the weaker one did not?
-/
namespace TrackerStrong

/-- Three counters of a request tracker. -/
structure Tracker where
  submitted : Nat
  completed : Nat
  inFlight : Nat

/-- What can happen to the tracker: a request arrives, or one in flight completes. -/
inductive Event where
  | submit
  | complete

/-- One event. A completion with nothing in flight changes nothing. -/
def step (s : Tracker) : Event → Tracker
  | Event.submit => { s with submitted := s.submitted + 1, inFlight := s.inFlight + 1 }
  | Event.complete =>
    if 0 < s.inFlight then { s with completed := s.completed + 1, inFlight := s.inFlight - 1 }
    else s

/-- The tracker after a run of events, newest first, starting from all zeros. -/
def run : List Event → Tracker
  | [] => { submitted := 0, completed := 0, inFlight := 0 }
  | e :: es => step (run es) e

/-- The stronger claim: every submitted request is completed or in flight. -/
theorem balanced (es : List Event) :
    (run es).completed + (run es).inFlight = (run es).submitted := by
  induction es with -- @at s1
  | nil => decide -- @at s2
  | cons e es ih =>
    cases e with -- @at s3
    | submit =>
      show (step (run es) Event.submit).completed + (step (run es) Event.submit).inFlight =
        (step (run es) Event.submit).submitted -- @at s4
      simp only [step] -- @at s5
      omega -- @at s6
    | complete =>
      show (step (run es) Event.complete).completed + (step (run es) Event.complete).inFlight =
        (step (run es) Event.complete).submitted -- @at s7
      by_cases h : 0 < (run es).inFlight -- @at s8
      · simp only [step, ite_eq_left h] -- @at s9
        omega -- @at s10
      · simp only [step, ite_eq_right h] -- @at s11
        omega -- @at s12

/-- The original claim follows from the stronger one. -/
theorem completed_le_submitted (es : List Event) :
    (run es).completed ≤ (run es).submitted := by
  have h := balanced es -- @at t1
  omega -- @at t2

end TrackerStrong
