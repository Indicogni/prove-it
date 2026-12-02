-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Std.Data.HashMap
/-!
# TwoBumps
Read-the-state item 20-03-st. Before you prove anything here, read the goal that `simp` left in
`demos/HashMapDerivedBEq.lean`, where `ClientId` derives `BEq` and `Hashable`, and answer the
questions in `ANSWERS.toml`. This file derives `DecidableEq` and `Hashable` instead. Two
requests from the same client: is the count two more?
-/
namespace TwoBumps

/-- The number a client sends with each request, so the server can tell clients apart. -/
structure ClientId where
  n : Nat
  deriving DecidableEq, Hashable, Repr

/-- Count one more request from client `c`; a client never seen before counts from 0. -/
def bump (m : Std.HashMap ClientId Nat) (c : ClientId) : Std.HashMap ClientId Nat :=
  m.insert c (m.getD c 0 + 1)

/-- Two requests from the same client add two to its count. -/
theorem bump_twice (m : Std.HashMap ClientId Nat) (c : ClientId) :
    (bump (bump m c) c).getD c 0 = m.getD c 0 + 2 := by
  -- >>> GAP g1 (read-state): unfold bump; the lemma from question 1 does the rest.
  sorry -- GAP
  -- <<< GAP g1

end TwoBumps
