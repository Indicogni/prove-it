-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# LeaseChecker
A breadth-first model checker with a budget of looks, run on the lease handoff and on the handoff
with expiry. The checker is ordinary code, and nothing here proves it right. When it reports a
trace, what would it take to believe the trace without believing the checker?
-/
namespace LeaseChecker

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

/-- The trace inside a `violation`, and the empty list for the other two answers. -/
def traceOf {A : Type} : Report A → List A
  | Report.violation trace => trace
  | Report.complete => []
  | Report.outOfFuel => []

#eval check handoff allActs twoLeaders start 20 -- @at complete20
#eval check handoff allActs twoLeaders start 5 -- @at handoff5
#eval check handoff allActs twoLeaders start 6 -- @at handoff6
#eval check withExpiry allActs twoLeaders start 6 -- @at fuel6
#eval checkBlind withExpiry allActs twoLeaders start 6 -- @at blind6
#eval check withExpiry allActs twoLeaders start 8 -- @at fuel8
#eval check withExpiry allActs twoLeaders start 9 -- @at fuel9
#eval (traceOf (check withExpiry allActs twoLeaders start 50)).length -- @at traceLength

/-- Run the events of a trace one after another, from `s`. The answer is `none` as soon as one
event cannot happen. -/
def replay {S A : Type} (next : S → A → Option S) : S → List A → Option S
  | s, [] => some s
  | s, a :: rest =>
    match next s a with
    | some t => replay next t rest
    | none => none

#eval replay withExpiry start [Act.grant, Act.deliver, Act.expire, Act.grant, Act.deliver] -- @at replayed

/-- The states some run of an executable model reaches: the two rules of `Reachable` from lesson
26-01, with `next s a = some t` in the place of a step. -/
inductive Reach {S A : Type} (next : S → A → Option S) (start : S) : S → Prop where
  | start : Reach next start start
  | step (s t : S) (a : A) (hs : Reach next start s) (ha : next s a = some t) : Reach next start t

/-- If replaying `a :: rest` from `s` ends in `t`, what does that say about the first event? -/
theorem replay_cons {S A : Type} (next : S → A → Option S) (s t : S) (a : A) (rest : List A)
    (h : replay next s (a :: rest) = some t) :
    ∃ u, next s a = some u ∧ replay next u rest = some t := by
  unfold replay at h -- @at r6
  split at h -- @at r7
  next u hu =>
    exact ⟨u, hu, h⟩ -- @at r8
  next hu =>
    cases h -- @at r9

/-- If replaying `path` from a reachable state `s` ends in `t`, is `t` reachable too? -/
theorem replay_reach {S A : Type} (next : S → A → Option S) (start : S) (path : List A) :
    ∀ s t, Reach next start s → replay next s path = some t → Reach next start t := by
  induction path with
  | nil =>
    intro s t hs h -- @at r1
    unfold replay at h -- @at r2
    cases h -- @at r3
    exact hs -- @at r4
  | cons a rest ih =>
    intro s t hs h -- @at r5
    obtain ⟨u, hu, hrest⟩ := replay_cons next s t a rest h -- @at r10
    exact ih u t (Reach.step s u a hs hu) hrest -- @at r11

/-- `decide` runs the checker inside a proof. Which side does it compute? -/
theorem found_with_fifty :
    check withExpiry allActs twoLeaders start 50 =
      Report.violation [Act.grant, Act.deliver, Act.expire, Act.grant, Act.deliver] := by
  decide

/-- The checker's trace, turned into a fact about the model `withExpiry`: some run of the handoff
with expiry reaches two leaders. -/
theorem two_leaders_real : ∃ s, Reach withExpiry start s ∧ twoLeaders s = true := by
  refine ⟨{ server := 0, inFlight := 0, leaders := 2 }, ?_, by decide⟩ -- @at w1
  exact replay_reach withExpiry start [Act.grant, Act.deliver, Act.expire, Act.grant, Act.deliver] -- @at w2
    start _ Reach.start (by decide)

/-- Two events on a counter that starts at 0: add 4, or add 6. -/
inductive Bump where
  | four
  | six
  deriving Repr, DecidableEq

/-- The counter as code. Every event can always happen. -/
def bump (n : Nat) : Bump → Option Nat
  | Bump.four => some (n + 4)
  | Bump.six => some (n + 6)

/-- The state to look for: 10. -/
def isTen (n : Nat) : Bool := n == 10

/-- Another state to look for: 7. -/
def isSeven (n : Nat) : Bool := n == 7

#eval check bump [Bump.four, Bump.six] isTen 0 50 -- @at ten
#eval check bump [Bump.four, Bump.six] isSeven 0 50 -- @at seven

/-- The search's answer for 10, turned into a theorem: 10 is reachable. -/
theorem ten_reachable : ∃ n, Reach bump 0 n ∧ isTen n = true := by
  refine ⟨10, ?_, by decide⟩ -- @at t1
  exact replay_reach bump 0 [Bump.four, Bump.six] 0 10 Reach.start (by decide) -- @at t2

end LeaseChecker
