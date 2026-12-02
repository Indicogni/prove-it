-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# TeammateRun
A teammate's run of the handoff with expiry: eight events, from the start to two leaders. Each
line below replays one more event of it. Read the states in your editor, one line at a time:
where does the run start to go wrong?
-/
namespace TeammateRun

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

/-- Run the events of a trace one after another, from `s`. The answer is `none` as soon as one
event cannot happen. -/
def replay {S A : Type} (next : S → A → Option S) : S → List A → Option S
  | s, [] => some s
  | s, a :: rest =>
    match next s a with
    | some t => replay next t rest
    | none => none

/-- The teammate's run, eight events long. -/
def teammateRun : List Act :=
  [Act.grant, Act.deliver, Act.release, Act.grant, Act.deliver, Act.expire, Act.grant, Act.deliver]

#eval replay withExpiry start [] -- @at e0
#eval replay withExpiry start [Act.grant] -- @at e1
#eval replay withExpiry start [Act.grant, Act.deliver] -- @at e2
#eval replay withExpiry start [Act.grant, Act.deliver, Act.release] -- @at e3
#eval replay withExpiry start [Act.grant, Act.deliver, Act.release, Act.grant] -- @at e4
#eval replay withExpiry start [Act.grant, Act.deliver, Act.release, Act.grant, Act.deliver] -- @at e5
#eval replay withExpiry start [Act.grant, Act.deliver, Act.release, Act.grant, Act.deliver, Act.expire] -- @at e6
#eval replay withExpiry start [Act.grant, Act.deliver, Act.release, Act.grant, Act.deliver, Act.expire, Act.grant] -- @at e7
#eval replay withExpiry start [Act.grant, Act.deliver, Act.release, Act.grant, Act.deliver, Act.expire, Act.grant, Act.deliver] -- @at e8

end TeammateRun
