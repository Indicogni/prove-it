-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# BooleanSoup
AI item 02-ai1. An assistant's fix for zombie sessions: its two declarations, copied unchanged
from `output/Session4.lean.txt`, add a fourth flag, `active`, and a check that reads only that
flag. Below them, two values you write as evidence. It leaves out the clock, the user and the token.
-/
namespace BooleanSoup

/-- The assistant's session type: the three flags of lesson 02-01, plus `active`, which the
assistant says "summarizes the other flags". -/
structure Session4 where
  loggedIn : Bool
  expired : Bool
  revoked : Bool
  active : Bool

/-- The assistant's check: may this session act? It reads one field. -/
def mayAct (s : Session4) : Bool := s.active

/-- Both values of `Bool`. -/
def bools : List Bool := [false, true]

/-- Every value of `Session4`, built by the course, not by the assistant: for each choice of
`loggedIn`, `expired`, `revoked` and `active`, one session. Evaluate expressions over it in the
browser version of this file. -/
def allSessions4 : List Session4 :=
  bools.flatMap fun a => bools.flatMap fun b => bools.flatMap fun c => bools.map fun d => ⟨a, b, c, d⟩

/-- A session that has been revoked, and that `mayAct` still lets act. -/
def stillZombie : Session4 :=
  -- >>> GAP g1 (ai): one value of `Session4`: revoked, and accepted by `mayAct`.
  { loggedIn := true, expired := false, revoked := true, active := true }
  -- <<< GAP g1

/-- How many of the values of `Session4` are revoked and yet marked `active`. -/
def revokedActiveCount : Nat :=
  -- >>> GAP g2 (ai): a number, found by evaluating over `allSessions4`.
  4
  -- <<< GAP g2

end BooleanSoup
