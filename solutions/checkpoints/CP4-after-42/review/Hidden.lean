-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-! Maintainer notes (not learner text; the shipped `check.toml` holds no answers). CP4 review
  (AUTHORING §7.11): one flaw, an index that the type proves in range and that points at the wrong
  slot. The teammate's `latest` reads `succ r.next`, the slot after the write cursor, which for a
  ring that has gone round once holds the second oldest reading (the oldest sits at `next`), not
  the newest: on 3 slots after writes 1, 2, 3 it reads 2 (master fixer: an earlier note said "the
  oldest"). The pull request argues
  that a `Fin` index is "proved correct by its type" (lesson 40-05, intrinsic against extrinsic: the
  type carries the invariant "in range" and nothing more) and blames the `Fin` arithmetic for the
  `sorry` in the acceptance check. With one slot (`n = 0`) both slots are the same, so a test on a
  one-slot ring passes; the hidden checks use rings of 3 and 5 slots. Fix: `pred r.next`, the slot
  before the cursor, where the last write went; `latest_write` then closes with the library's
  `pred_succ` (`simp [Ring.latest, Ring.write, pred_succ]`). Graded as a learner definition (§5.1
  kind 6) by the locked `latest_write` and the `#guard`s below. Wrong fixes: `r.slots r.next`
  (the slot the next write overwrites: the oldest reading, or the empty slot) fails the third and
  fourth guards; a fix that stores the latest reading in a new field cannot be written, because the
  structure is the team's and lies outside the region.
-/
namespace Gauge.Hidden
open Gauge

/-- An empty ring of `n + 1` slots, every slot 0, writing to slot 0 first. -/
def empty (n : Nat) : Ring n := ⟨fun _ => 0, 0⟩

/-- `xs` written in order into `r`. -/
def writeAll {n : Nat} (r : Ring n) : List Nat → Ring n
  | [] => r
  | x :: xs => writeAll (r.write x) xs

-- @lesson 40-05
#guard ((empty 2).write 7).latest == 7

-- @lesson 40-05
#guard (writeAll (empty 2) [1, 2]).latest == 2

-- @lesson 40-05
#guard (writeAll (empty 2) [1, 2, 3]).latest == 3

-- @lesson 40-05
#guard (writeAll (empty 2) [1, 2, 3, 4, 5]).latest == 5

-- @lesson 40-05
#guard (writeAll (empty 4) [10, 20, 30, 40, 50, 60, 70]).latest == 70

end Gauge.Hidden
