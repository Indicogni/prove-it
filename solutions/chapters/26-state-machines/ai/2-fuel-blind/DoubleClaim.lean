-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# DoubleClaim
AI item 26-ai2. An assistant's model of a work queue and its model check, copied unchanged from
`output/QueueCheck.lean.txt`, then the course's `replay`, `Reach` and `replay_reach` from lesson
26-02, then the two theorems you prove. It leaves out which worker holds the job, and time itself:
a timeout is one event.
-/
namespace DoubleClaim

/-- One job in a work queue, counted by where its copies are: visible in the queue (a worker can
claim it), held by workers, or finished. -/
structure Queue where
  visible : Nat
  working : Nat
  finished : Nat
  deriving Repr, DecidableEq

/-- One job, waiting in the queue. -/
def start : Queue := { visible := 1, working := 0, finished := 0 }

/-- A worker claims the job; a worker finishes it; or the job's visibility timeout runs out and
the queue shows the job again. -/
inductive Act where
  | claim
  | finish
  | timeout
  deriving Repr, DecidableEq

/-- The queue as code: `none` when the event cannot happen. A timeout does not tell the worker
that still holds the job. -/
def queueNext (s : Queue) : Act → Option Queue
  | Act.claim =>
    if 0 < s.visible then some { s with visible := s.visible - 1, working := s.working + 1 }
    else none
  | Act.finish =>
    if 0 < s.working then some { s with working := s.working - 1, finished := s.finished + 1 }
    else none
  | Act.timeout =>
    if s.visible = 0 ∧ 0 < s.working then some { s with visible := s.visible + 1 } else none

/-- Every event, in the order the search tries them. -/
def allActs : List Act := [Act.claim, Act.finish, Act.timeout]

/-- The bad states: two workers process the job at the same time. -/
def twoWorkers (s : Queue) : Bool := 2 ≤ s.working

/-- Breadth-first search for a bad state. `true`: no bad state found. -/
def bfsOk {S A : Type} [DecidableEq S] (next : S → A → Option S) (acts : List A) (bad : S → Bool) :
    Nat → List S → List S → Bool
  | 0, _, _ => true
  | _ + 1, _, [] => true
  | fuel + 1, seen, s :: queue =>
    if s ∈ seen then bfsOk next acts bad fuel seen queue
    else if bad s then false
    else bfsOk next acts bad fuel (s :: seen) (queue ++ acts.filterMap (next s))

/-- Model check from `start`. -/
def noBadState {S A : Type} [DecidableEq S] (next : S → A → Option S) (acts : List A)
    (bad : S → Bool) (start : S) (fuel : Nat) : Bool :=
  bfsOk next acts bad fuel [] [start]

/-- Model checked: no job is ever processed by two workers at once. -/
theorem no_double_processing : noBadState queueNext allActs twoWorkers start 4 = true := by
  decide

/-- Run the events of a trace one after another, from `s`. The answer is `none` as soon as one
event cannot happen. -/
def replay {S A : Type} (next : S → A → Option S) : S → List A → Option S
  | s, [] => some s
  | s, a :: rest =>
    match next s a with
    | some t => replay next t rest
    | none => none

/-- The states some run of an executable model reaches: the two rules of `Reachable` from lesson
26-01, with `next s a = some t` in the place of a step. -/
inductive Reach {S A : Type} (next : S → A → Option S) (start : S) : S → Prop where
  | start : Reach next start start
  | step (s t : S) (a : A) (hs : Reach next start s) (ha : next s a = some t) : Reach next start t

/-- If replaying `path` from a reachable state `s` ends in `t`, is `t` reachable too? -/
theorem replay_reach {S A : Type} (next : S → A → Option S) (start : S) (path : List A) :
    ∀ s t, Reach next start s → replay next s path = some t → Reach next start t := by
  induction path with
  | nil =>
    intro s t hs h
    unfold replay at h
    cases h
    exact hs
  | cons a rest ih =>
    intro s t hs h
    unfold replay at h
    split at h
    next u hu =>
      exact ih u t (Reach.step s u a hs hu) h
    next hu =>
      cases h


/-- The assistant's search, with a larger budget. -/
-- >>> GAP g1 (ai): let Lean run the search with this budget.
theorem more_fuel : noBadState queueNext allActs twoWorkers start 20 = false := by
  decide
-- <<< GAP g1

/-- Some run of the queue has two workers holding the job at once. -/
-- >>> GAP g2 (ai): name the bad state, then certify a run that reaches it.
theorem double_claim_reachable : ∃ s, Reach queueNext start s ∧ twoWorkers s = true := by
  refine ⟨{ visible := 0, working := 2, finished := 0 }, ?_, by decide⟩
  exact replay_reach queueNext start [Act.claim, Act.timeout, Act.claim] start _ Reach.start
    (by decide)
-- <<< GAP g2

end DoubleClaim
