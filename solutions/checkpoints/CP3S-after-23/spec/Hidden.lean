-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-! Maintainer notes (not learner text; the shipped `check.toml` holds no answers). CP3-S spec item
  (CURRICULUM §4.8, CP3-S row: a spec for a list function, graded by decidable mutation, and an
  overflow fix). Part A: `spec` is a mutation item (§5.1 kind 4) on the supplied `route`, decided on
  `inputs` below against the hand mutants M1–M11 and the killable systematic mutants of `route`.
  M8 (a default backend for unknown routes), M9 (route 0 never matched) and M10 (backend 0 for an
  empty table) were added in round 1: without them, half of soundness (cheat C11) and a statement
  guarded by `q.2 ≠ []` or `q.1 ≠ 0` (C13, C14) passed. M11 (routes compared at 16 bits) and the
  large routes of the inputs refuse a statement guarded by a small bound such as `q.1 < 10` (C12).
  The reference statement is two properties, sound (`none`, or the backend of an entry for that
  route) and complete (an entry for the route means an answer), each bounded by the table so that
  `decide` can evaluate it on a concrete pair. Which duplicate wins is outside it (the README's
  closing question); no hand mutant returns the last match, because the reference does not kill it.
  Part B: `pages` is a learner definition (§5.1 kind 6), graded by the locked `pages_toNat` and the
  `#guard`s below. The reference is `if 0 < n then (n - 1) / 4096 + 1 else 0`. Any definition at
  64 bits that proves `pages_toNat` passes: the grader checks the value, not how it is computed, so a
  repair that lets the sum wrap and corrects it afterwards passes too (round 1; the README says so). `grind` is denied in the item
  (it closes `pages_toNat` after `unfold pages`), as in Gate 23. Interleaves 22-04 (sound and
  complete), 12-01 and 12-04 (statements that kill mutants), 10-02 (what `decide` can evaluate),
  08-01 (induction on a list), 23-01, 23-02 and 23-04 (the `.toNat` route, a pinned counterexample,
  a repair that never wraps).
-/
namespace Gateway.Hidden
open Gateway

/-- The (route, table) pairs every statement is decided on: an empty table; a hit and a miss in a
one-entry table; a hit in third place (a scan that stops after two entries is wrong); a route that
comes after a larger one (a scan that assumes a sorted table is wrong); a duplicate route; a miss
in a longer table; route 0; backends that differ from their routes, and one that equals its route;
large routes, hit and miss, and one that equals a small route modulo 2 ^ 16 (M11). -/
def inputs : List (Nat × List (Nat × Nat)) :=
  [(1, []), (1, [(1, 10)]), (2, [(1, 10)]), (3, [(1, 10), (2, 20), (3, 30)]),
   (2, [(5, 50), (2, 20), (1, 10)]), (7, [(7, 70), (7, 71)]), (4, [(1, 10), (2, 20), (3, 30), (5, 50)]),
   (0, [(0, 5)]), (2, [(1, 2), (3, 4)]), (9, [(8, 80), (9, 9)]),
   (6, [(1, 10), (2, 20), (3, 30), (4, 40), (5, 50), (6, 60)]),
   (1000, [(1000, 7)]), (100000, [(3, 30), (100000, 1)]), (65541, [(5, 50)])]

-- @lesson 23-01
#guard pages 0 == 0

-- @lesson 23-04
#guard pages 1 == 1

-- @lesson 23-04
#guard pages 4096 == 1

-- @lesson 23-04
#guard pages 4097 == 2

-- @lesson 23-02
#guard pages 0xFFFF_FFFF_FFFF_FFFF == 0x10_0000_0000_0000

-- @lesson 23-02
#guard pages 0xFFFF_FFFF_FFFF_F001 == 0x10_0000_0000_0000

end Gateway.Hidden
