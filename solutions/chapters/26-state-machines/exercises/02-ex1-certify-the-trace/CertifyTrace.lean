-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# CertifyTrace
Warm-up for lesson 26-02. A lock service whose server grants the lease again when it hears
nothing back about a grant in flight. The model checker of the lesson finds a trace to two
leaders; you turn that trace into a theorem. The checker itself is not proved correct here.
-/
namespace CertifyTrace

/-- What the checker reports: every reachable state was seen and none is bad; a list of events
that leads from the start to a bad state; or the budget ran out first. -/
inductive Report (A : Type) where
  | complete
  | violation (trace : List A)
  | outOfFuel
  deriving Repr, DecidableEq

/-- The states one event away from `s`, each with the events that reached it (`path`, then `a`). -/
def successors {S A : Type} (next : S → A → Option S) (s : S) (path : List A) :
    List A → List (S × List A)
  | [] => []
  | a :: rest =>
    match next s a with
    | some t => (t, path ++ [a]) :: successors next s path rest
    | none => successors next s path rest

/-- Breadth-first search. `seen` holds the states already looked at; `queue` the states still to
look at, oldest first, each with its path. Each unit of fuel looks at one queued state. -/
def bfs {S A : Type} [DecidableEq S] (next : S → A → Option S) (acts : List A) (bad : S → Bool) :
    Nat → List S → List (S × List A) → Report A
  | 0, _, _ => Report.outOfFuel
  | _ + 1, _, [] => Report.complete
  | fuel + 1, seen, (s, path) :: queue =>
    if s ∈ seen then bfs next acts bad fuel seen queue
    else if bad s then Report.violation path
    else bfs next acts bad fuel (s :: seen) (queue ++ successors next s path acts)

/-- Search from `start` with a budget of `fuel` looks. -/
def check {S A : Type} [DecidableEq S] (next : S → A → Option S) (acts : List A) (bad : S → Bool)
    (start : S) (fuel : Nat) : Report A :=
  bfs next acts bad fuel [] [(start, [])]

/-- Where the lease is. Each field counts the copies of the lease in one place. -/
structure Lease where
  server : Nat
  inFlight : Nat
  leaders : Nat
  deriving Repr, DecidableEq

/-- The lock service starts with the lease at the server. -/
def start : Lease := { server := 1, inFlight := 0, leaders := 0 }

/-- The four events of the handoff, and `regrant`: the server hears nothing back about a grant
in flight, assumes it was lost, and grants the lease again, to another node. -/
inductive Act where
  | grant
  | deliver
  | release
  | drop
  | regrant
  deriving Repr, DecidableEq

/-- The handoff as code: `none` when the event cannot happen. It has no `regrant`. -/
def handoff (s : Lease) : Act → Option Lease
  | Act.grant =>
    if 0 < s.server then some { s with server := s.server - 1, inFlight := s.inFlight + 1 } else none
  | Act.deliver =>
    if 0 < s.inFlight then some { s with inFlight := s.inFlight - 1, leaders := s.leaders + 1 }
    else none
  | Act.release =>
    if 0 < s.leaders then some { s with server := s.server + 1, leaders := s.leaders - 1 } else none
  | Act.drop => if 0 < s.inFlight then some { s with inFlight := s.inFlight - 1 } else none
  | Act.regrant => none

/-- The handoff with a regrant: when no copy is at the server and a grant is in flight, the server
may send a second grant. The first grant may still arrive. -/
def withRegrant (s : Lease) : Act → Option Lease
  | Act.regrant =>
    if s.server = 0 ∧ 0 < s.inFlight then some { s with inFlight := s.inFlight + 1 } else none
  | a => handoff s a

/-- Every event, in the order the checker tries them. -/
def allActs : List Act := [Act.grant, Act.deliver, Act.release, Act.drop, Act.regrant]

/-- The bad states: two or more leaders. -/
def twoLeaders (s : Lease) : Bool := 2 ≤ s.leaders

-- Run this line in your editor first: what does the checker report?
#eval check withRegrant allActs twoLeaders start 50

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


/-- Some run of the handoff with a regrant reaches two leaders. -/
-- >>> GAP g1 (warm-up): name the bad state, then certify the checker's trace with `replay_reach`.
theorem regrant_two_leaders : ∃ s, Reach withRegrant start s ∧ twoLeaders s = true := by
  refine ⟨{ server := 0, inFlight := 0, leaders := 2 }, ?_, by decide⟩
  exact replay_reach withRegrant start [Act.grant, Act.regrant, Act.deliver, Act.deliver] start _
    Reach.start (by decide)
-- <<< GAP g1

end CertifyTrace
