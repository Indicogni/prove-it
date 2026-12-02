-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# LeaseHook
The chapter 26 hook. A lock service hands one lease from node to node by messages. Ten thousand
random runs of fifty events each never show two leaders. Then an induction proof of "at most one
leader" stops in one case. Which state is it stuck on, and can any run reach that state?
-/
namespace LeaseHook

/-- Where the one lease is. Each field counts the copies of the lease in one place. -/
structure Lease where
  server : Nat
  inFlight : Nat
  leaders : Nat
  deriving Repr, DecidableEq

/-- The lock service starts with the lease at the server. -/
def start : Lease := { server := 1, inFlight := 0, leaders := 0 }

/-- What can happen next. -/
inductive Act where
  | grant
  | deliver
  | release
  | drop
  deriving Repr, DecidableEq

/-- One step: in state `s`, the event `a` can happen and leads to the third state. -/
inductive Step : Lease → Act → Lease → Prop where
  | grant (s : Lease) (h : 0 < s.server) :
      Step s Act.grant { s with server := s.server - 1, inFlight := s.inFlight + 1 }
  | deliver (s : Lease) (h : 0 < s.inFlight) :
      Step s Act.deliver { s with inFlight := s.inFlight - 1, leaders := s.leaders + 1 }
  | release (s : Lease) (h : 0 < s.leaders) :
      Step s Act.release { s with server := s.server + 1, leaders := s.leaders - 1 }
  | drop (s : Lease) (h : 0 < s.inFlight) :
      Step s Act.drop { s with inFlight := s.inFlight - 1 }

/-- The states some run can reach from `start`. -/
inductive Reachable : Lease → Prop where
  | start : Reachable start
  | step (s t : Lease) (a : Act) (hs : Reachable s) (ha : Step s a t) : Reachable t

/-- The same four events as code that runs: `none` when the event cannot happen. -/
def next (s : Lease) : Act → Option Lease
  | Act.grant =>
    if 0 < s.server then some { s with server := s.server - 1, inFlight := s.inFlight + 1 } else none
  | Act.deliver =>
    if 0 < s.inFlight then some { s with inFlight := s.inFlight - 1, leaders := s.leaders + 1 }
    else none
  | Act.release =>
    if 0 < s.leaders then some { s with server := s.server + 1, leaders := s.leaders - 1 } else none
  | Act.drop => if 0 < s.inFlight then some { s with inFlight := s.inFlight - 1 } else none

/-- A pseudo-random number generator (a linear congruential generator): the next seed. -/
def nextSeed (x : Nat) : Nat := (x * 1103515245 + 12345) % 2147483648

/-- The event a seed picks. -/
def pick (x : Nat) : Act :=
  match x / 65536 % 4 with
  | 0 => Act.grant
  | 1 => Act.deliver
  | 2 => Act.release
  | _ => Act.drop

/-- Run `k` random events from `s` (an event that cannot happen leaves the state alone) and count
the states with two or more leaders. -/
def walk : Nat → Nat → Lease → Nat
  | 0, _, _ => 0
  | k + 1, seed, s =>
    let seed' := nextSeed seed
    let t := (next s (pick seed')).getD s
    (if 2 ≤ t.leaders then 1 else 0) + walk k seed' t

/-- `n` random runs of fifty events each, every run from `start` with its own seed. -/
def sightings : Nat → Nat → Nat
  | 0, _ => 0
  | n + 1, seed => walk 50 seed start + sightings n (nextSeed (seed + 7))

/-- info: 0 -/
#guard_msgs in
#eval sightings 10000 1

/--
error: unsolved goals
case step.deliver
t s : Lease
hs : Reachable s
ih : s.leaders ≤ 1
hd : 0 < s.inFlight
⊢ s.leaders + 1 ≤ 1
-/
#guard_msgs in
theorem at_most_one_leader (t : Lease) (h : Reachable t) : t.leaders ≤ 1 := by
  induction h with
  | start => decide
  | step s u a hs ha ih =>
    cases ha with
    | grant hg => exact ih
    | deliver hd =>
      show s.leaders + 1 ≤ 1
    | release hl =>
      show s.leaders - 1 ≤ 1
      omega
    | drop hd => exact ih

end LeaseHook
