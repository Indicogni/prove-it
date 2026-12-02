-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# BfsSound
Stretch for lesson 26-02. The lesson trusted no part of the checker: each trace it reported was
replayed and certified on its own. Here you prove, once, that every `violation` the checker
reports replays to a bad state, for every model, every budget and every trace. Nothing here says
the checker finds every bad state, or that `complete` means safe.
-/
namespace BfsSound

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

/-- The four events of the handoff, and `expire`: the server's timer runs out and it takes the
lease back, while the leader may still be acting. -/
inductive Act where
  | grant
  | deliver
  | release
  | drop
  | expire
  deriving Repr, DecidableEq

/-- The handoff as code: `none` when the event cannot happen. It has no `expire`. -/
def handoff (s : Lease) : Act → Option Lease
  | Act.grant =>
    if 0 < s.server then some { s with server := s.server - 1, inFlight := s.inFlight + 1 } else none
  | Act.deliver =>
    if 0 < s.inFlight then some { s with inFlight := s.inFlight - 1, leaders := s.leaders + 1 }
    else none
  | Act.release =>
    if 0 < s.leaders then some { s with server := s.server + 1, leaders := s.leaders - 1 } else none
  | Act.drop => if 0 < s.inFlight then some { s with inFlight := s.inFlight - 1 } else none
  | Act.expire => none

/-- The handoff with expiry: when no copy is at the server and a node leads, the server may take
the lease back. The leader is not told. -/
def withExpiry (s : Lease) : Act → Option Lease
  | Act.expire => if s.server = 0 ∧ 0 < s.leaders then some { s with server := s.server + 1 } else none
  | a => handoff s a

/-- Every event, in the order the checker tries them. -/
def allActs : List Act := [Act.grant, Act.deliver, Act.release, Act.drop, Act.expire]

/-- The bad states: two or more leaders. -/
def twoLeaders (s : Lease) : Bool := 2 ≤ s.leaders

/-- Run the events of a trace one after another, from `s`. The answer is `none` as soon as one
event cannot happen. -/
def replay {S A : Type} (next : S → A → Option S) : S → List A → Option S
  | s, [] => some s
  | s, a :: rest =>
    match next s a with
    | some t => replay next t rest
    | none => none

/-- Replaying one more event at the end is one more call to `next`. -/
-- >>> GAP g1 (stretch): induction on the path; in the step case, split on the first event.
theorem replay_snoc {S A : Type} (next : S → A → Option S) (path : List A) (a : A) :
    ∀ s u, replay next s path = some u → replay next s (path ++ [a]) = next u a := by
  sorry -- GAP
-- <<< GAP g1

/-- Every entry `successors` adds to the queue replays from the start to its state. -/
-- >>> GAP g2 (stretch): induction on the events; `replay_snoc` handles the new entry.
theorem successors_ok {S A : Type} (next : S → A → Option S) (start s : S) (path : List A)
    (hs : replay next start path = some s) (acts : List A) :
    ∀ e ∈ successors next s path acts, replay next start e.2 = some e.1 := by
  sorry -- GAP
-- <<< GAP g2

/-- The search keeps a promise: every queued entry replays to its state. So every trace it
reports replays to a bad state. -/
-- >>> GAP g3 (stretch): induction on the fuel, then follow each branch of `bfs`.
theorem bfs_sound {S A : Type} [DecidableEq S] (next : S → A → Option S) (acts : List A)
    (bad : S → Bool) (start : S) (fuel : Nat) :
    ∀ (seen : List S) (queue : List (S × List A)) (tr : List A),
      (∀ e ∈ queue, replay next start e.2 = some e.1) →
      bfs next acts bad fuel seen queue = Report.violation tr →
      ∃ s, replay next start tr = some s ∧ bad s = true := by
  sorry -- GAP
-- <<< GAP g3

/-- Every trace `check` reports replays from the start to a bad state. -/
-- >>> GAP g4 (stretch): `bfs_sound` with the starting queue.
theorem check_sound {S A : Type} [DecidableEq S] (next : S → A → Option S) (acts : List A)
    (bad : S → Bool) (start : S) (fuel : Nat) (tr : List A)
    (h : check next acts bad start fuel = Report.violation tr) :
    ∃ s, replay next start tr = some s ∧ bad s = true := by
  sorry -- GAP
-- <<< GAP g4

/-- Witness: `check_sound` applied to the expiry run of the lesson. -/
theorem check_sound_witness :
    ∃ s, replay withExpiry start [Act.grant, Act.deliver, Act.expire, Act.grant, Act.deliver] =
      some s ∧ twoLeaders s = true :=
  check_sound withExpiry allActs twoLeaders start 50 _ (by decide)

end BfsSound
