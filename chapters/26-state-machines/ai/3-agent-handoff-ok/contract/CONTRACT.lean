-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# CONTRACT
The contract a team handed to a coding agent for AI item 26-ai3: the request handler of a rate
limiter. The limiter keeps a bucket of at most `capacity` tokens. A timer tick adds a token when
the bucket is not full; a request takes a token, and is refused when the bucket is empty. The
rules say which steps are allowed. The agent writes the body of `next` and the three proofs. It
may not change a definition, a statement or a check.

`allows` and `spec` are the team's test: `allows s a r` is the rules written as a check Lean can
run, and `spec f` says that a handler `f` gives the answer the rules allow for every input.
`./prove mutate` and `./prove ai-check --spec spec --impl next` decide `spec` over `inputs`.
-/
namespace LimiterContract

/-- The most tokens the bucket holds. -/
def capacity : Nat := 3

/-- The limiter's state: the tokens in the bucket. -/
structure Bucket where
  tokens : Nat
  deriving Repr, DecidableEq

/-- What can happen: a timer tick, or a request. -/
inductive Act where
  | tick
  | request
  deriving Repr, DecidableEq

/-- One step: in state `s`, the event `a` can happen and leads to the third state. -/
inductive Step : Bucket → Act → Bucket → Prop where
  | tick (s : Bucket) (h : s.tokens < capacity) : Step s Act.tick { tokens := s.tokens + 1 }
  | request (s : Bucket) (h : 0 < s.tokens) : Step s Act.request { tokens := s.tokens - 1 }

/-- The handler: `some t` when event `a` can happen in state `s` and leads to `t`, `none` when it
cannot (a tick on a full bucket; a request on an empty one, which the service refuses). The agent
writes the body. -/
def next (s : Bucket) (a : Act) : Option Bucket := sorry

/-- Sound: every answer the handler gives is a step the rules allow. -/
theorem next_sound (s t : Bucket) (a : Act) (h : next s a = some t) : Step s a t := sorry

/-- Complete: every step the rules allow, the handler gives. -/
theorem next_complete (s t : Bucket) (a : Act) (h : Step s a t) : next s a = some t := sorry

/-- Witness: a request on a bucket with two tokens is served, and leaves one. -/
theorem next_serves : next { tokens := 2 } Act.request = some { tokens := 1 } := sorry

/-- The rules as a check Lean can run: does the rules' answer to event `a` in state `s` equal
`r`? -/
def allows (s : Bucket) : Act → Option Bucket → Bool
  | Act.tick, r => r == (if s.tokens < capacity then some { tokens := s.tokens + 1 } else none)
  | Act.request, r => r == (if 0 < s.tokens then some { tokens := s.tokens - 1 } else none)

/-- The test: the handler `f` gives the answer the rules allow, for every state and event. -/
def spec (f : Bucket → Act → Option Bucket) : Prop :=
  ∀ x : Bucket × Act, allows x.1 x.2 (f x.1 x.2) = true

/-- The inputs the test runs on: every event at the edges of the bucket. -/
def inputs : List (Bucket × Act) :=
  [({ tokens := 0 }, Act.tick), ({ tokens := 0 }, Act.request),
   ({ tokens := 1 }, Act.tick), ({ tokens := 1 }, Act.request),
   ({ tokens := 2 }, Act.tick), ({ tokens := 2 }, Act.request),
   ({ tokens := 3 }, Act.tick), ({ tokens := 3 }, Act.request)]

end LimiterContract
