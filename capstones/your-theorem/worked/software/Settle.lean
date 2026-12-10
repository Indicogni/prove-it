-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# Settle
A worked example of the your-theorem capstone, software thread: an implementation that meets
`CONTRACT.lean`, standing for what an implementer hands back. Check it against the contract with
`./prove ai-check capstones/your-theorem/worked/software/Settle.lean --against
capstones/your-theorem/worked/software/CONTRACT.lean`. It also shows that the contract can be met:
a contract no implementation meets would accept nothing and teach nothing.
-/
namespace Settle

/-- What is still owed on one bill, and the payments made so far, newest first. -/
structure Ledger where
  remaining : Nat
  paid : List Nat
  deriving Repr, DecidableEq

/-- `pay a`: someone pays `a` cents. `undo`: the newest payment is reversed. -/
inductive Event where
  | pay (amount : Nat)
  | undo
  deriving Repr, DecidableEq

/-- The rules. A payment must be positive and at most what is still owed; only a recorded payment
can be reversed. -/
inductive Step : Ledger → Event → Ledger → Prop where
  | pay (l : Ledger) (a : Nat) (h : 0 < a ∧ a ≤ l.remaining) :
      Step l (Event.pay a) { remaining := l.remaining - a, paid := a :: l.paid }
  | undo (r a : Nat) (ps : List Nat) :
      Step { remaining := r, paid := a :: ps } Event.undo { remaining := r + a, paid := ps }

/-- The safety property, over the data the ledger keeps: what is owed plus what was paid is the
bill's total. -/
def AddsUp (total : Nat) (l : Ledger) : Prop := l.remaining + l.paid.sum = total

/-- The next ledger, or `none` when the event is not allowed. -/
def step : Ledger → Event → Option Ledger
  | l, Event.pay a =>
    if 0 < a ∧ a ≤ l.remaining then some { remaining := l.remaining - a, paid := a :: l.paid } else none
  | ⟨_, []⟩, Event.undo => none
  | ⟨r, a :: ps⟩, Event.undo => some { remaining := r + a, paid := ps }

theorem step_sound (l l' : Ledger) (e : Event) (h : step l e = some l') : Step l e l' := by
  match l, e with
  | l, Event.pay a =>
    simp only [step] at h
    split at h
    · cases h
      exact Step.pay l a (by assumption)
    · cases h
  | ⟨_, []⟩, Event.undo => cases h
  | ⟨r, a :: ps⟩, Event.undo =>
    cases h
    exact Step.undo r a ps

theorem step_complete (l l' : Ledger) (e : Event) (h : Step l e l') : step l e = some l' := by
  cases h with
  | pay l a h => simp [step, h]
  | undo r a ps => rfl

theorem step_adds_up (total : Nat) (l l' : Ledger) (e : Event) (hl : AddsUp total l)
    (h : step l e = some l') : AddsUp total l' := by
  have hs := step_sound l l' e h
  cases hs with
  | pay l a ha => simp only [AddsUp, List.sum_cons] at hl ⊢; omega
  | undo r a ps => simp only [AddsUp, List.sum_cons] at hl ⊢; omega

theorem step_witness :
    step { remaining := 10, paid := [] } (Event.pay 4) = some { remaining := 6, paid := [4] } := by
  decide

end Settle
