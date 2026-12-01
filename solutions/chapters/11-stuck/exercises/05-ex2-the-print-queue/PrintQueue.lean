-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# PrintQueue
Core (code) for lesson 11-05. A shared printer counts the jobs added, printed and still waiting.
No run prints more jobs than were added. The direct induction on that claim gets stuck; which
stronger claim carries it?
-/
namespace PrintQueue

/-- Three counters of a shared printer: jobs added, jobs printed, jobs still waiting. -/
structure Queue where
  added : Nat
  printed : Nat
  waiting : Nat

/-- What can happen: a batch of `k` jobs arrives, or the printer prints one waiting job. -/
inductive Event where
  | add (k : Nat)
  | print

/-- One event. Printing with nothing waiting changes nothing. -/
def step (q : Queue) : Event → Queue
  | Event.add k => { q with added := q.added + k, waiting := q.waiting + k }
  | Event.print =>
    if 0 < q.waiting then { q with printed := q.printed + 1, waiting := q.waiting - 1 }
    else q

/-- The queue after a list of events, newest first, starting empty. -/
def run : List Event → Queue
  | [] => { added := 0, printed := 0, waiting := 0 }
  | e :: es => step (run es) e

/-- The stronger claim: every job added is printed or still waiting. -/
theorem printed_add_waiting (es : List Event) :
    (run es).printed + (run es).waiting = (run es).added := by
  induction es with
  | nil => decide
  | cons e es ih =>
    cases e with
    | add k =>
      -- >>> GAP g1 (core): open run and step, then arithmetic with ih.
      simp only [run, step]
      omega
      -- <<< GAP g1
    | print =>
      by_cases h : 0 < (run es).waiting
      case pos =>
        -- >>> GAP g2 (core): a job is waiting, so the printer prints it.
        simp only [run, step, ite_eq_left h]
        omega
        -- <<< GAP g2
      case neg =>
        -- >>> GAP g3 (core): nothing is waiting, so nothing changes.
        simp only [run, step, ite_eq_right h]
        omega
        -- <<< GAP g3

/-- The claim you wanted: no run prints more jobs than were added. -/
-- >>> GAP g4 (core): use printed_add_waiting at es.
theorem printed_le_added (es : List Event) : (run es).printed ≤ (run es).added := by
  have h := printed_add_waiting es
  omega
-- <<< GAP g4

end PrintQueue
