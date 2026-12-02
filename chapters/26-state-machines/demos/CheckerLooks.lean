-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# CheckerLooks
The model checker of lesson 26-02, one look at a time. Each unit of fuel is one look: it takes the
oldest state from the queue and checks it. The handoff has four reachable states. How many looks
does the search need before it can say `complete`, and how many before it finds two leaders when
the lease can expire?
-/
namespace CheckerLooks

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

/-- A state as its three counts: (server, in flight, leaders). -/
def showLease (s : Lease) : String := s!"({s.server}, {s.inFlight}, {s.leaders})"

/-- The same search as `bfs`, writing one line per look instead of a report. `n` numbers the
looks; each line names the state the look takes from the queue, what the look does with it, how
many states have been seen, and the queue after it. The `#guard` lines at the end check that
`check` stops at the same looks. -/
def looks (next : Lease → Act → Option Lease) (acts : List Act) (bad : Lease → Bool) :
    Nat → Nat → List Lease → List (Lease × List Act) → List String
  | n, 0, _, _ => [s!"after look {n - 1}: no fuel left: outOfFuel"]
  | n, _ + 1, _, [] => [s!"look {n}: queue empty: complete"]
  | n, fuel + 1, seen, (s, path) :: queue =>
    if s ∈ seen then
      s!"look {n}: {showLease s} seen before, skipped" :: looks next acts bad (n + 1) fuel seen queue
    else if bad s then [s!"look {n}: {showLease s} bad: violation"]
    else
      let q := queue ++ successors next s path acts
      let shown := " ".intercalate (q.map (fun e => showLease e.1))
      s!"look {n}: {showLease s} new; seen {seen.length + 1}; queue {shown}" ::
        looks next acts bad (n + 1) fuel (s :: seen) q

/-- A list of lines, printed one per line. -/
structure Lines where
  lines : List String

instance : Repr Lines where
  reprPrec l _ := Std.Format.joinSep (l.lines.map Std.Format.text) Std.Format.line

/--
info: look 1: (1, 0, 0) new; seen 1; queue (0, 1, 0)
look 2: (0, 1, 0) new; seen 2; queue (0, 0, 1) (0, 0, 0)
look 3: (0, 0, 1) new; seen 3; queue (0, 0, 0) (1, 0, 0)
look 4: (0, 0, 0) new; seen 4; queue (1, 0, 0)
look 5: (1, 0, 0) seen before, skipped
look 6: queue empty: complete
-/
#guard_msgs in
#eval Lines.mk (looks handoff allActs twoLeaders 1 20 [] [(start, [])])

/--
info: look 1: (1, 0, 0) new; seen 1; queue (0, 1, 0)
look 2: (0, 1, 0) new; seen 2; queue (0, 0, 1) (0, 0, 0)
look 3: (0, 0, 1) new; seen 3; queue (0, 0, 0) (1, 0, 0) (1, 0, 1)
look 4: (0, 0, 0) new; seen 4; queue (1, 0, 0) (1, 0, 1)
look 5: (1, 0, 0) seen before, skipped
look 6: (1, 0, 1) new; seen 5; queue (0, 1, 1) (2, 0, 0)
look 7: (0, 1, 1) new; seen 6; queue (2, 0, 0) (0, 0, 2) (1, 1, 0) (0, 0, 1) (1, 1, 1)
look 8: (2, 0, 0) new; seen 7; queue (0, 0, 2) (1, 1, 0) (0, 0, 1) (1, 1, 1) (1, 1, 0)
look 9: (0, 0, 2) bad: violation
-/
#guard_msgs in
#eval Lines.mk (looks withExpiry allActs twoLeaders 1 20 [] [(start, [])])

/-! The printout is the real checker's: `check` itself stops at the same looks. -/

#guard check handoff allActs twoLeaders start 5 = Report.outOfFuel
#guard check handoff allActs twoLeaders start 6 = Report.complete
#guard check withExpiry allActs twoLeaders start 6 = Report.outOfFuel
#guard check withExpiry allActs twoLeaders start 8 = Report.outOfFuel
#guard check withExpiry allActs twoLeaders start 9 =
  Report.violation [Act.grant, Act.deliver, Act.expire, Act.grant, Act.deliver]

end CheckerLooks
