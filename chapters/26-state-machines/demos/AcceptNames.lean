-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# AcceptNames
The rule `accept` of the fenced storage has four arguments: the state, the token `k`, and the two
guards `hk` and `hf`. After `cases` on a step whose event is `Act.deliver 1`, an alternative
written `| accept hk hf` gives two names. Which arguments do they land on?
-/
namespace AcceptNames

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

/-- Two leases issued, and node B's write under token 2 accepted. Node A's write under token 1 is
still in the network. -/
def afterTwo : Store := { issued := 2, sent := [2, 1], fence := 2, accepted := [2] }

/--
error: Tactic `decide` proved that the proposition
  ¬1 ∈ afterTwo.sent
is false
---
trace: case accept
hf : 1 ∈ afterTwo.sent
hf✝ : afterTwo.fence ≤ 1
⊢ False
-/
#guard_msgs in
theorem late_write_refused
    (h : Step afterTwo (Act.deliver 1) { afterTwo with fence := 1, accepted := [1, 2] }) :
    False := by
  cases h with
  | accept hk hf =>
    trace_state
    exact absurd hf (by decide)

/-- The same proof with the token named `_`: every argument lands where it was meant to. -/
theorem late_write_refused'
    (h : Step afterTwo (Act.deliver 1) { afterTwo with fence := 1, accepted := [1, 2] }) :
    False := by
  cases h with
  | accept _ hk hf => exact absurd hf (by decide)

end AcceptNames
