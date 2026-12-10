-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# CONTRACT_KILLS
A worked example of the your-theorem capstone, software thread (milestone 7): three wrong
implementations an implementer could hand back for `CONTRACT.lean`, and for each one the
contract's statement that rejects it, proved false. The definitions are copied from the contract,
which stays free of anything the implementer does not have to meet.
-/
namespace ContractKills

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

/-- Wrong 1: it never checks the amount, so a payment above what is owed is taken, and
`remaining - a` stops at zero. -/
def stepNoCheck : Ledger → Event → Option Ledger
  | l, Event.pay a => some { remaining := l.remaining - a, paid := a :: l.paid }
  | ⟨_, []⟩, Event.undo => none
  | ⟨r, a :: ps⟩, Event.undo => some { remaining := r + a, paid := ps }

/-- `step_adds_up` rejects it: 7 cents paid on a bill with 5 still owed. -/
theorem noCheck_killed : ¬ ∀ (total : Nat) (l l' : Ledger) (e : Event),
    AddsUp total l → stepNoCheck l e = some l' → AddsUp total l' := by
  intro h
  have h1 := h 5 { remaining := 5, paid := [] } { remaining := 0, paid := [7] } (Event.pay 7)
    rfl (by decide)
  simp [AddsUp] at h1

/-- Wrong 2: it lowers what is owed and forgets to record the payment. -/
def stepForget : Ledger → Event → Option Ledger
  | l, Event.pay a =>
    if 0 < a ∧ a ≤ l.remaining then some { remaining := l.remaining - a, paid := l.paid } else none
  | ⟨_, []⟩, Event.undo => none
  | ⟨r, a :: ps⟩, Event.undo => some { remaining := r + a, paid := ps }

/-- `step_adds_up` rejects it too: after paying 4 of 10, the ledger adds up to 6. -/
theorem forget_killed : ¬ ∀ (total : Nat) (l l' : Ledger) (e : Event),
    AddsUp total l → stepForget l e = some l' → AddsUp total l' := by
  intro h
  have h1 := h 10 { remaining := 10, paid := [] } { remaining := 6, paid := [] } (Event.pay 4)
    rfl (by decide)
  simp [AddsUp] at h1

/-- Wrong 3: it refuses every event. It is sound, and it keeps every ledger adding up, because it
never takes a step. -/
def stepNothing (_ : Ledger) (_ : Event) : Option Ledger := none

theorem nothing_is_sound (l l' : Ledger) (e : Event) (h : stepNothing l e = some l') : Step l e l' := by
  cases h

/-- `step_complete` rejects it: the rules allow paying 4 of 10. -/
theorem nothing_killed : ¬ ∀ (l l' : Ledger) (e : Event), Step l e l' → stepNothing l e = some l' := by
  intro h
  have h1 := h { remaining := 10, paid := [] } { remaining := 6, paid := [4] } (Event.pay 4)
    (Step.pay { remaining := 10, paid := [] } 4 (by decide))
  cases h1

/-- So does the witness. -/
theorem nothing_fails_witness :
    stepNothing { remaining := 10, paid := [] } (Event.pay 4) ≠ some { remaining := 6, paid := [4] } := by
  decide

end ContractKills
