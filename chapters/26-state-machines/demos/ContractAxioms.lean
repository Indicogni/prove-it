-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ContractAxioms
A contract before the agent has written anything: the handler's body and a theorem's proof are
both `sorry`. What does `#print axioms` list for that theorem?
-/
namespace ContractAxioms

/-- A lock service that numbers its leases, and the storage they write to. Values are left out:
only the token each write carries matters here. -/
structure Store where
  issued : Nat
  sent : List Nat
  fence : Nat
  accepted : List Nat
  deriving Repr, DecidableEq

/-- The write handler, not written yet. -/
def handle (s : Store) (k : Nat) : Option Store := sorry

/-- An accepted write never moves the fence down. -/
theorem handle_monotone (s t : Store) (k : Nat) (h : handle s k = some t) :
    s.fence ≤ t.fence := sorry

/-- info: 'ContractAxioms.handle_monotone' depends on axioms: [sorryAx] -/
#guard_msgs in
#print axioms handle_monotone

end ContractAxioms
