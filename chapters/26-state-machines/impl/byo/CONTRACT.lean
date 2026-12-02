-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# CONTRACT
The contract for the optional bring-your-own-assistant exercise of lesson 26-05: a circuit
breaker, the guard a service puts in front of a dependency that may fail. While the breaker is
closed, calls go through and failures are counted; at the third failure in a row it trips, and
calls are refused. When a cool-down ends, it lets one trial call through: a success closes it, a
failure trips it again.

You own this file. Hand it to an assistant with `PROMPT.txt`; the assistant writes the body of
`next` and the proofs, and may not change a definition, a statement or a check. Then judge its
reply with `./prove ai-check <reply> --against chapters/26-state-machines/impl/byo/CONTRACT.lean`.
-/
namespace BreakerContract

/-- The failures in a row that trip the breaker. -/
def limit : Nat := 3

/-- Closed: calls go through. Tripped: calls are refused. Trial: one call goes through, to test
the dependency. -/
inductive Mode where
  | closed
  | tripped
  | trial
  deriving Repr, DecidableEq

/-- The breaker's state: its mode, and the failures in a row since the last success. -/
structure Breaker where
  mode : Mode
  failures : Nat
  deriving Repr, DecidableEq

/-- A new breaker is closed and has seen no failure. -/
def start : Breaker := { mode := Mode.closed, failures := 0 }

/-- What can happen: a call succeeds, a call fails, or the cool-down ends. -/
inductive Act where
  | success
  | failure
  | cooled
  deriving Repr, DecidableEq

/-- One step: in state `s`, the event `a` can happen and leads to the third state. -/
inductive Step : Breaker → Act → Breaker → Prop where
  | ok (s : Breaker) (h : s.mode = Mode.closed) :
      Step s Act.success { s with failures := 0 }
  | fail (s : Breaker) (h : s.mode = Mode.closed) (hl : s.failures + 1 < limit) :
      Step s Act.failure { s with failures := s.failures + 1 }
  | trip (s : Breaker) (h : s.mode = Mode.closed) (hl : limit ≤ s.failures + 1) :
      Step s Act.failure { mode := Mode.tripped, failures := s.failures + 1 }
  | cool (s : Breaker) (h : s.mode = Mode.tripped) :
      Step s Act.cooled { s with mode := Mode.trial }
  | recover (s : Breaker) (h : s.mode = Mode.trial) :
      Step s Act.success { mode := Mode.closed, failures := 0 }
  | retrip (s : Breaker) (h : s.mode = Mode.trial) :
      Step s Act.failure { s with mode := Mode.tripped }

/-- The breaker as code: `some t` when event `a` can happen in state `s` and leads to `t`, `none`
when it cannot. The assistant writes the body. -/
def next (s : Breaker) (a : Act) : Option Breaker := sorry

/-- Sound: every answer `next` gives is a step the rules allow. -/
theorem next_sound (s t : Breaker) (a : Act) (h : next s a = some t) : Step s a t := sorry

/-- Complete: every step the rules allow, `next` gives. -/
theorem next_complete (s t : Breaker) (a : Act) (h : Step s a t) : next s a = some t := sorry

/-- Witness: the third failure in a row trips a closed breaker. -/
theorem next_trips :
    next { mode := Mode.closed, failures := 2 } Act.failure =
      some { mode := Mode.tripped, failures := 3 } := sorry

end BreakerContract
