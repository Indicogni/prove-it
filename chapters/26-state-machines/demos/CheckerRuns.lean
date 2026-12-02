-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# CheckerRuns
A small model checker: breadth-first search over the states a model can reach, with a budget of
looks (fuel). It runs on the lease handoff, and on the handoff with expiry, with a small budget and
a large one. A second checker answers `Option`: `some` path when it finds a bad state, `none`
otherwise. What does each say, and which answers can you act on?
-/
namespace CheckerRuns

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

/-- The same search, answering `some path` for a bad state and `none` for everything else. -/
def bfsBlind {S A : Type} [DecidableEq S] (next : S → A → Option S) (acts : List A) (bad : S → Bool) :
    Nat → List S → List (S × List A) → Option (List A)
  | 0, _, _ => none
  | _ + 1, _, [] => none
  | fuel + 1, seen, (s, path) :: queue =>
    if s ∈ seen then bfsBlind next acts bad fuel seen queue
    else if bad s then some path
    else bfsBlind next acts bad fuel (s :: seen) (queue ++ successors next s path acts)

/-- The fuel-blind checker from `start`. -/
def checkBlind {S A : Type} [DecidableEq S] (next : S → A → Option S) (acts : List A)
    (bad : S → Bool) (start : S) (fuel : Nat) : Option (List A) :=
  bfsBlind next acts bad fuel [] [(start, [])]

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

/-- info: CheckerRuns.Report.complete -/
#guard_msgs in
#eval check handoff allActs twoLeaders start 20

/-- info: CheckerRuns.Report.outOfFuel -/
#guard_msgs in
#eval check withExpiry allActs twoLeaders start 6

/-- info: none -/
#guard_msgs in
#eval checkBlind withExpiry allActs twoLeaders start 6

/--
info: CheckerRuns.Report.violation
  [CheckerRuns.Act.grant,
   CheckerRuns.Act.deliver,
   CheckerRuns.Act.expire,
   CheckerRuns.Act.grant,
   CheckerRuns.Act.deliver]
-/
#guard_msgs in
#eval check withExpiry allActs twoLeaders start 50

end CheckerRuns
