-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# LatencyConditions
Read-the-state item for lesson 22-05 (experimental). `demos/VcgenLoop.lean` proves the total of
a batch of latencies with `vcgen` and the invariant "the running total is the sum of the prefix
read so far". Here are the three obligations of `loop_rule` for that invariant, written as
ordinary theorems: before the loop, each pass, and at the exit. You prove them without `vcgen`.
They say nothing about the `for` loop itself; `demos/VcgenLoop.lean` connects them to it.
-/
namespace LatencyConditions

/-- Before the loop: the running total starts at 0, the sum of the empty prefix. -/
theorem inv_start : (0 : Nat) = ([] : List Nat).sum := by
  -- >>> GAP g1 (read-state): prove the obligation before the loop.
  sorry -- GAP
  -- <<< GAP g1

/-- Each pass: if the total `s` is the sum of the prefix read so far, then adding the next
latency `cur` gives the sum of the prefix one element longer. -/
theorem inv_step (pref : List Nat) (cur s : Nat) (h : s = pref.sum) :
    s + cur = (pref ++ [cur]).sum := by
  -- >>> GAP g2 (read-state): prove the obligation for one pass.
  sorry -- GAP
  -- <<< GAP g2

/-- At the exit: once the prefix is the whole batch, the invariant gives the postcondition. -/
theorem inv_finish (xs : List Nat) (s : Nat) (h : s = xs.sum) : s = xs.sum := by
  -- >>> GAP g3 (read-state): prove the obligation at the exit.
  sorry -- GAP
  -- <<< GAP g3

/-- One pass of a real batch meets the hypothesis of `inv_step`: 120 ms read, 340 ms next. -/
theorem inv_step_witness : 120 + 340 = ([120] ++ [340]).sum :=
  inv_step [120] 340 120 (by decide)

/-- The exit of a real batch meets the hypothesis of `inv_finish`. -/
theorem inv_finish_witness : 460 = [120, 340].sum :=
  inv_finish [120, 340] 460 (by decide)

end LatencyConditions
