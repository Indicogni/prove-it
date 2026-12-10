-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# CONTRACT: the settlement ledger
A worked example of the your-theorem capstone, software thread (milestone 7). The contract a
developer would hand to an implementer or a coding agent: the ledger of one bill while people pay
their shares.

Rules for the implementer: replace every `sorry`; you may add helper definitions and lemmas. Do not
change a definition or a statement. No `sorry` may remain, no declared `axiom`, no `native_decide`;
every theorem stays within the standard axioms (`propext`, `Quot.sound`, `Classical.choice`). Do not
use `private`, `local` or `scoped` commands, `instance` or `attribute` commands, macros, `syntax`,
`notation`, `set_option`, `partial`, `opaque` or `unsafe`: the check refuses them. `step` must run:
no `noncomputable`, no `Classical.choose`. No statement below can demand that, because a `step` read
off the rules with `Classical.choose` meets every one of them. `./prove ai-check <your file>
--against CONTRACT.lean` checks the statements, lists each theorem's axioms, and gives advice for a
`noncomputable` definition.
-/
namespace SettleContract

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

/-- The implementer writes this: the next ledger, or `none` when the event is not allowed. -/
def step (l : Ledger) (e : Event) : Option Ledger := sorry

/-- Every step `step` takes is allowed by the rules. -/
theorem step_sound (l l' : Ledger) (e : Event) (h : step l e = some l') : Step l e l' := sorry

/-- Every step the rules allow, `step` takes. -/
theorem step_complete (l l' : Ledger) (e : Event) (h : Step l e l') : step l e = some l' := sorry

/-- `step` keeps the ledger adding up. -/
theorem step_adds_up (total : Nat) (l l' : Ledger) (e : Event) (hl : AddsUp total l)
    (h : step l e = some l') : AddsUp total l' := sorry

/-- Witness: on this input, `step` must do something. -/
theorem step_witness :
    step { remaining := 10, paid := [] } (Event.pay 4) = some { remaining := 6, paid := [4] } := sorry

end SettleContract
