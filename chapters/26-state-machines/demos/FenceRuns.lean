-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# FenceRuns
The model checker of lesson 26-02 on the storage of lesson 26-04, with fencing and without. With
fencing, the tokens grow without end, so the reachable states never run out. What can the
checker say about that model, and what can `decide` confirm about it?
-/
namespace FenceRuns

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

/-- A lock service that numbers its leases, and the storage they write to. Values are left out:
only the token each write carries matters here. -/
structure Store where
  issued : Nat
  sent : List Nat
  fence : Nat
  accepted : List Nat
  deriving Repr, DecidableEq

/-- No lease issued, nothing sent, nothing stored. -/
def start : Store := { issued := 0, sent := [], fence := 0, accepted := [] }

/-- `lease`: the lock service issues the next token, and its holder sends a write under it.
`deliver k`: the network delivers a write sent under token `k`. -/
inductive Act where
  | lease
  | deliver (k : Nat)
  deriving Repr, DecidableEq

/-- The fenced storage as code: `none` when the event cannot happen. -/
def fenced (s : Store) : Act → Option Store
  | Act.lease => some { s with issued := s.issued + 1, sent := (s.issued + 1) :: s.sent }
  | Act.deliver k =>
    if k ∈ s.sent ∧ s.fence ≤ k then some { s with fence := k, accepted := k :: s.accepted }
    else none

/-- The same storage with the fence check left out. -/
def unfenced (s : Store) : Act → Option Store
  | Act.lease => some { s with issued := s.issued + 1, sent := (s.issued + 1) :: s.sent }
  | Act.deliver k =>
    if k ∈ s.sent then some { s with fence := k, accepted := k :: s.accepted } else none

/-- The events the checker tries: a new lease, and the delivery of the first three tokens. -/
def acts : List Act := [Act.lease, Act.deliver 1, Act.deliver 2, Act.deliver 3]

/-- Bad: some accepted write carries a token above the fence, so the fence went down. -/
def staleWrite (s : Store) : Bool := !(decide (∀ j ∈ s.accepted, j ≤ s.fence))

/-- A state of the storage on one line. -/
def showStore (s : Store) : String :=
  s!"issued {s.issued}, sent {s.sent}, fence {s.fence}, accepted {s.accepted}"

/-- Run the events one at a time from `s`, one line per event: the state after it, marked when an
accepted token is above the fence, or "refused" when the event cannot happen. -/
def rows (next : Store → Act → Option Store) : Store → List (String × Act) → List String
  | _, [] => []
  | s, (label, a) :: rest =>
    match next s a with
    | some t =>
      let mark := if staleWrite t then "   <- a token above the fence" else ""
      s!"{label}: {showStore t}{mark}" :: rows next t rest
    | none => [s!"{label}: refused"]

/-- The timeline of lesson 26-04: A's lease, B's lease, B's write, then A's late write. -/
def timeline : List (String × Act) :=
  [("lease", Act.lease), ("lease", Act.lease), ("deliver 2", Act.deliver 2),
    ("deliver 1", Act.deliver 1)]

/-- A list of lines, printed one per line. -/
structure Lines where
  lines : List String

instance : Repr Lines where
  reprPrec l _ := Std.Format.joinSep (l.lines.map Std.Format.text) Std.Format.line

/--
info: lease: issued 1, sent [1], fence 0, accepted []
lease: issued 2, sent [2, 1], fence 0, accepted []
deliver 2: issued 2, sent [2, 1], fence 2, accepted [2]
deliver 1: refused
-/
#guard_msgs in
#eval Lines.mk (rows fenced start timeline)

/--
info: lease: issued 1, sent [1], fence 0, accepted []
lease: issued 2, sent [2, 1], fence 0, accepted []
deliver 2: issued 2, sent [2, 1], fence 2, accepted [2]
deliver 1: issued 2, sent [2, 1], fence 1, accepted [1, 2]   <- a token above the fence
-/
#guard_msgs in
#eval Lines.mk (rows unfenced start timeline)

/-- info: FenceRuns.Report.outOfFuel -/
#guard_msgs in
#eval check fenced acts staleWrite start 200

theorem unfenced_violation :
    check unfenced acts staleWrite start 200 =
      Report.violation [Act.lease, Act.lease, Act.deliver 2, Act.deliver 1] := by
  decide

/--
error: maximum recursion depth has been reached
use `set_option maxRecDepth <num>` to increase limit
use `set_option diagnostics true` to get diagnostic information
-/
#guard_msgs in
theorem fenced_out_of_fuel : check fenced acts staleWrite start 200 = Report.outOfFuel := by
  decide

theorem fenced_out_of_fuel' : check fenced acts staleWrite start 200 = Report.outOfFuel := by
  decide +kernel

end FenceRuns
