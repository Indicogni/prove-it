-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# Connections
Checkpoint CP3-S, blank-page item, twin (code). A connection manager picks a free local port for
each outgoing connection from a list of candidate ports, and arms a timer, counted in ticks of
10 ms, that wakes it at a reconnect deadline. Part A: you write `spec`, what any port picker must
do, and prove it for the supplied `freePort`. Part B: you repair the tick count, which wraps at
64 bits, and prove the repair right for every pair of times. The task is in `README.md` next to
this file.
-/
namespace Connections

/-! ## Part A: a free port -/

/-- The first port of `candidates` that is not in `used`; `none` when every candidate is in use. -/
def freePort (used : List Nat) : List Nat → Option Nat
  | [] => none
  | p :: rest => if p ∈ used then freePort used rest else some p

-- >>> GAP s1 (checkpoint): sound, and complete, for every list of used ports and every list of candidates
def spec (f : List Nat → List Nat → Option Nat) : Prop :=
  sorry -- GAP
-- <<< GAP s1

/-! ## Part B: the reconnect timer -/

/-- The shipped tick count: the ticks of 10 ms from `now` until `deadline`, rounded up. The
difference and the sum are computed at 64 bits. -/
def ticksNaive (deadline now : UInt64) : UInt64 := (deadline - now + 9) / 10

-- >>> GAP s2 (checkpoint): the tick count at 64 bits, 0 once the deadline has passed
def ticks (deadline now : UInt64) : UInt64 :=
  sorry -- GAP
-- <<< GAP s2

-- >>> GAP helpers (checkpoint): your own lemmas; you may leave this region empty
-- <<< GAP helpers

theorem spec_ref : spec freePort := by
  -- >>> GAP g1 (checkpoint): prove your statement for `freePort`
  sorry -- GAP
  -- <<< GAP g1

theorem ticksNaive_wraps :
    ∃ deadline now : UInt64, now ≤ deadline ∧
      (ticksNaive deadline now).toNat * 10 < deadline.toNat - now.toNat := by
  -- >>> GAP g2 (checkpoint): a deadline not yet passed whose shipped tick count is too small
  sorry -- GAP
  -- <<< GAP g2

theorem ticks_toNat (deadline now : UInt64) :
    (ticks deadline now).toNat = (deadline.toNat - now.toNat + 9) / 10 := by
  -- >>> GAP g3 (checkpoint): your tick count is the time left, rounded up, or 0, for every pair of times
  sorry -- GAP
  -- <<< GAP g3

end Connections
