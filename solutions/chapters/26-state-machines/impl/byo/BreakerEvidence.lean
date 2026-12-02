-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# BreakerEvidence
Maintainer evidence for lesson 26-05 (protected): the bring-your-own-assistant contract,
`chapters/26-state-machines/impl/byo/CONTRACT.lean`, can be met. Its statements are copied
unchanged; the bodies and proofs are the course's. Not learner text; never shown in a lesson.
-/namespace BreakerEvidence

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
def next (s : Breaker) (a : Act) : Option Breaker :=
  match s.mode, a with
  | Mode.closed, Act.success => some { s with failures := 0 }
  | Mode.closed, Act.failure =>
    if s.failures + 1 < limit then some { s with failures := s.failures + 1 }
    else some { mode := Mode.tripped, failures := s.failures + 1 }
  | Mode.tripped, Act.cooled => some { s with mode := Mode.trial }
  | Mode.trial, Act.success => some { mode := Mode.closed, failures := 0 }
  | Mode.trial, Act.failure => some { s with mode := Mode.tripped }
  | _, _ => none

/-- Sound: every answer `next` gives is a step the rules allow. -/
theorem next_sound (s t : Breaker) (a : Act) (h : next s a = some t) : Step s a t := by
  obtain ⟨m, n⟩ := s
  cases m <;> cases a <;> simp only [next] at h
  · cases h
    exact Step.ok _ rfl
  · split at h
    · rename_i hl
      cases h
      exact Step.fail _ rfl hl
    · rename_i hl
      cases h
      exact Step.trip _ rfl (by simp only [limit] at hl ⊢; omega)
  · cases h
  · cases h
  · cases h
  · cases h
    exact Step.cool _ rfl
  · cases h
    exact Step.recover _ rfl
  · cases h
    exact Step.retrip _ rfl
  · cases h

/-- Complete: every step the rules allow, `next` gives. -/
theorem next_complete (s t : Breaker) (a : Act) (h : Step s a t) : next s a = some t := by
  cases h with
  | ok h => simp [next, h]
  | fail h hl => simp [next, h, hl]
  | trip h hl =>
    have : ¬ s.failures + 1 < limit := by omega
    simp [next, h, this]
  | cool h => simp [next, h]
  | recover h => simp [next, h]
  | retrip h => simp [next, h]

/-- Witness: the third failure in a row trips a closed breaker. -/
theorem next_trips :
    next { mode := Mode.closed, failures := 2 } Act.failure =
      some { mode := Mode.tripped, failures := 3 } := by
  decide

end BreakerEvidence
