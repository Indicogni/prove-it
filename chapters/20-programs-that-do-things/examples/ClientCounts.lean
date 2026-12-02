-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Std.Data.HashMap
/-!
# ClientCounts
A rate limiter counts the requests of each client in a `Std.HashMap`, keyed by a client id.
`ClientId` derives `DecidableEq` and `Hashable`. After `bump m c`, is the count for `c` one more
than before, and which library fact says so?
-/
namespace ClientCounts

/-- The number a client sends with each request, so the server can tell clients apart. -/
structure ClientId where
  n : Nat
  deriving DecidableEq, Hashable, Repr

/-- Count one more request from client `c`; a client never seen before counts from 0. -/
def bump (m : Std.HashMap ClientId Nat) (c : ClientId) : Std.HashMap ClientId Nat :=
  m.insert c (m.getD c 0 + 1)

#eval (bump (bump (bump {} ⟨1⟩) ⟨2⟩) ⟨1⟩).getD ⟨1⟩ 0 -- @at count1

#eval (bump (bump (bump {} ⟨1⟩) ⟨2⟩) ⟨1⟩).getD ⟨2⟩ 0 -- @at count2

/-- After a bump, the count for that client is one more than before. -/
theorem bump_count (m : Std.HashMap ClientId Nat) (c : ClientId) :
    (bump m c).getD c 0 = m.getD c 0 + 1 := by
  simp only [bump] -- @at c1
  simp only [Std.HashMap.getD_insert_self] -- @at c2

end ClientCounts
