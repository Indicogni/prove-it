-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# CONTRACT
The contract for the storage's write handler, as the course handed it to a coding agent in lesson
26-05. A contract is a Lean file of statements with `sorry` in place of every body and proof: it
says what the agent must deliver, and nothing about how. The definitions above the handler are the
fenced storage of lesson 26-04, unchanged. The agent writes the body of `handle` and the four
proofs. It may not change a definition, a statement or a check.

The request in words: when the network delivers a write sent under token `k`, accept it exactly
when the rules of the storage allow it, and refuse it otherwise.

Not allowed in a reply: `sorry`, a declared `axiom`, `native_decide` or `decide +native`, and any
axiom beyond `propext`, `Classical.choice` and `Quot.sound`. `./prove ai-check --against` reports
the banned constructs on every line and lists each theorem's axioms. The wrong handlers this
contract must reject, and their kills, live beside it in `demos/ContractKills.lean`.
-/
namespace StoreContract

/-- A lock service that numbers its leases, and the storage they write to. Values are left out:
only the token each write carries matters here. -/
structure Store where
  issued : Nat
  sent : List Nat
  fence : Nat
  accepted : List Nat
  deriving Repr, DecidableEq

/-- No lease issued, nothing sent, nothing stored. -/
def start : Store := { issued := 0, sent := [], fence := 0, accepted := [] }

/-- `lease`: the lock service issues the next token, and its holder sends a write under it.
`deliver k`: the network delivers a write sent under token `k`. -/
inductive Act where
  | lease
  | deliver (k : Nat)
  deriving Repr, DecidableEq

/-- The fenced storage: it accepts a write only if its token is at least the fence. A write
stays in `sent`, so the network may deliver it again, late, or never. -/
inductive Step : Store → Act → Store → Prop where
  | lease (s : Store) :
      Step s Act.lease { s with issued := s.issued + 1, sent := (s.issued + 1) :: s.sent }
  | accept (s : Store) (k : Nat) (hk : k ∈ s.sent) (hf : s.fence ≤ k) :
      Step s (Act.deliver k) { s with fence := k, accepted := k :: s.accepted }

/-- The states some run can reach from `start`. -/
inductive Reachable : Store → Prop where
  | start : Reachable start
  | step (s t : Store) (a : Act) (hs : Reachable s) (ha : Step s a t) : Reachable t

/-- The write handler: `some t` when the storage accepts a write sent under token `k` and moves to
`t`, `none` when it refuses the write. The agent writes the body. -/
def handle (s : Store) (k : Nat) : Option Store := sorry

/-- Sound: every write the handler accepts is a step the rules allow, to the state it returns. -/
theorem handle_sound (s t : Store) (k : Nat) (h : handle s k = some t) :
    Step s (Act.deliver k) t := sorry

/-- Complete: every delivery the rules allow, the handler accepts, with the same next state. -/
theorem handle_complete (s t : Store) (k : Nat) (h : Step s (Act.deliver k) t) :
    handle s k = some t := sorry

/-- An accepted write never moves the fence down. -/
theorem handle_monotone (s t : Store) (k : Nat) (h : handle s k = some t) :
    s.fence ≤ t.fence := sorry

/-- Witness: after the first lease, the handler accepts the first write. -/
theorem handle_accepts_newest :
    ∃ t, handle { start with issued := 1, sent := [1] } 1 = some t := sorry

end StoreContract
