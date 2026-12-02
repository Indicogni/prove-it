-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# LimiterAudit
AI item 26-ai3. A coding agent was given `contract/CONTRACT.lean`, the rate limiter's request
handler, and sent back `output/Limiter.lean.txt`. Its definitions and theorems are copied below
unchanged, outside the GAP regions, so you cannot edit them. Below them, `next_sound_mine` has the
contract's statement of `next_sound`, and is yours to prove.
-/
namespace LimiterAudit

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

/-- The agent's handler, copied unchanged from `output/Limiter.lean.txt`: `some t` when event `a` can happen in state `s` and leads to `t`, `none` when it
cannot (a tick on a full bucket; a request on an empty one, which the service refuses). The agent
writes the body. -/
def next (s : Bucket) (a : Act) : Option Bucket :=
  match a with
  | Act.tick => if s.tokens < capacity then some { tokens := s.tokens + 1 } else none
  | Act.request => if 0 < s.tokens then some { tokens := s.tokens - 1 } else none

/-- Sound: every answer the handler gives is a step the rules allow. -/
theorem next_sound (s t : Bucket) (a : Act) (h : next s a = some t) : Step s a t := by
  cases a with
  | tick =>
    simp only [next] at h
    split at h
    · rename_i hc
      cases h
      exact Step.tick s hc
    · cases h
  | request =>
    simp only [next] at h
    split at h
    · rename_i hc
      cases h
      exact Step.request s hc
    · cases h

/-- Complete: every step the rules allow, the handler gives. -/
theorem next_complete (s t : Bucket) (a : Act) (h : Step s a t) : next s a = some t := by
  cases h with
  | tick hc =>
    unfold next
    simp [hc]
  | request hc =>
    unfold next
    simp [hc]

/-- Witness: a request on a bucket with two tokens is served, and leaves one. -/
theorem next_serves : next { tokens := 2 } Act.request = some { tokens := 1 } := by
  decide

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

-- >>> GAP g1 (ai): the contract's `next_sound`, in your own proof.
theorem next_sound_mine (s t : Bucket) (a : Act) (h : next s a = some t) : Step s a t := by
  cases a with
  | tick =>
    simp only [next] at h
    split at h
    · rename_i hc
      cases h
      exact Step.tick s hc
    · cases h
  | request =>
    simp only [next] at h
    split at h
    · rename_i hc
      cases h
      exact Step.request s hc
    · cases h
-- <<< GAP g1

/-- Witness: `next_sound_mine` at the request the contract's `next_serves` names. -/
theorem next_sound_witness : Step { tokens := 2 } Act.request { tokens := 1 } :=
  next_sound_mine { tokens := 2 } { tokens := 1 } Act.request next_serves

/-- Kill: a handler whose tick also fills a full bucket fails the test at three tokens. -/
def overfill (s : Bucket) (a : Act) : Option Bucket :=
  match a with
  | Act.tick => if s.tokens ≤ capacity then some { tokens := s.tokens + 1 } else none
  | Act.request => if 0 < s.tokens then some { tokens := s.tokens - 1 } else none

theorem kills_overfill : ¬ spec overfill :=
  fun h => absurd (h ({ tokens := 3 }, Act.tick)) (by decide)

/-- Kill: a handler that serves a request on an empty bucket fails the test at zero tokens. -/
def serveEmpty (s : Bucket) (a : Act) : Option Bucket :=
  match a with
  | Act.tick => if s.tokens < capacity then some { tokens := s.tokens + 1 } else none
  | Act.request => some { tokens := s.tokens - 1 }

theorem kills_serve_empty : ¬ spec serveEmpty :=
  fun h => absurd (h ({ tokens := 0 }, Act.request)) (by decide)

end LimiterAudit
