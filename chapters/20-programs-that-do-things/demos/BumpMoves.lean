-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Std.Data.HashMap
/-!
# BumpMoves
The rate limiter's counter of commit b, for two client id types. `DerivedClient` gets `==` and
`hash` from `deriving BEq, Hashable`; `DecidedClient` from `deriving DecidableEq, Hashable`. Both
counters run and count the same. After `bump m c`, is the count for `c` one more, and which moves
prove it for which key type?
-/
namespace BumpMoves

/-- A client id whose `==` comes from `deriving BEq`. -/
structure DerivedClient where
  n : Nat
  deriving BEq, Hashable, Repr

/-- A client id whose `==` comes from `deriving DecidableEq`. -/
structure DecidedClient where
  n : Nat
  deriving DecidableEq, Hashable, Repr

/-- Count one more request from client `c`, for any key type a hash map accepts. -/
def bump {α : Type} [BEq α] [Hashable α] (m : Std.HashMap α Nat) (c : α) : Std.HashMap α Nat :=
  m.insert c (m.getD c 0 + 1)

/-- With the derived `==`: is the count one more after a bump? -/
theorem derived_count (m : Std.HashMap DerivedClient Nat) (c : DerivedClient) :
    (bump m c).getD c 0 = m.getD c 0 + 1 := by
  unfold bump -- @at k1
  sorry

/-- With the `==` that `DecidableEq` supplies: the same question. -/
theorem decided_count (m : Std.HashMap DecidedClient Nat) (c : DecidedClient) :
    (bump m c).getD c 0 = m.getD c 0 + 1 := by
  unfold bump -- @at k2
  exact Std.HashMap.getD_insert_self -- @at k3

end BumpMoves
