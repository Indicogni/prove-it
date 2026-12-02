-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Std.Data.HashMap
/-!
# RateCounter
Core item for lesson 20-03. A rate limiter counts the requests of each client in a
`Std.HashMap`, keyed by the client's id. A bump must add one to that client's count and leave
every other client's count alone. Which hash map facts say so, and what do they ask of `ClientId`?
-/
namespace RateCounter

/-- The number a client sends with each request, so the server can tell clients apart. -/
structure ClientId where
  n : Nat
  deriving DecidableEq, Hashable, Repr

/-- Count one more request from client `c`; a client never seen before counts from 0. -/
def bump (m : Std.HashMap ClientId Nat) (c : ClientId) : Std.HashMap ClientId Nat :=
  m.insert c (m.getD c 0 + 1)

/-- After a bump, the count for that client is one more than before. -/
theorem bump_count (m : Std.HashMap ClientId Nat) (c : ClientId) :
    (bump m c).getD c 0 = m.getD c 0 + 1 := by
  -- >>> GAP g1 (core): unfold bump and let simp use the hash map lemma for the key it inserted.
  simp [bump]
  -- <<< GAP g1

/-- A bump for client `c` leaves the count of every other client `d` as it was. -/
theorem bump_other (m : Std.HashMap ClientId Nat) (c d : ClientId) (h : c ≠ d) :
    (bump m c).getD d 0 = m.getD d 0 := by
  -- >>> GAP g2 (core): the lemma for a lookup at another key gives an if; h decides it.
  simp [bump, Std.HashMap.getD_insert, h]
  -- <<< GAP g2

/-- Witness: clients 1 and 2 are different, so `bump_other` applies to them. -/
theorem bump_other_witness :
    (bump {} ⟨1⟩).getD ⟨2⟩ 0 = ({} : Std.HashMap ClientId Nat).getD ⟨2⟩ 0 := by
  apply bump_other
  -- >>> GAP g3 (core): show that client 1 is not client 2.
  decide
  -- <<< GAP g3

end RateCounter
