-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Std.Data.HashMap
/-!
# HashMapDerivedBEq
A rate limiter counts requests per client in a `Std.HashMap`. The key type `ClientId` derives
`BEq` and `Hashable`, and the counter works when run. After `bump m c`, the count for `c` should
be one more than before. Can `simp` prove it with the library's hash map lemmas?
-/
namespace HashMapDerivedBEq

structure ClientId where
  n : Nat
  deriving BEq, Hashable, Repr

/-- Count one more request from client `c`. -/
def bump (m : Std.HashMap ClientId Nat) (c : ClientId) : Std.HashMap ClientId Nat :=
  m.insert c (m.getD c 0 + 1)

/-- info: 2 -/
#guard_msgs in
#eval (bump (bump (bump {} ⟨1⟩) ⟨2⟩) ⟨1⟩).getD ⟨1⟩ 0

theorem bump_count (m : Std.HashMap ClientId Nat) (c : ClientId) :
    (bump m c).getD c 0 = m.getD c 0 + 1 := by
  simp [bump]

end HashMapDerivedBEq
