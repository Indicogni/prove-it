-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-! Maintainer notes (not learner text; the shipped `check.toml` holds no answers). CP4 spec item,
  mathematics variant, twin: the same item as the primary for a signal's schedule. The prose pins
  "the shortest number of minutes after which the schedule is the same schedule; a schedule that
  never comes back has no cycle, and 0 minutes do not count". Four references (`light` 6, whose
  shift by 1 agrees at minute 0; `beacon` 1; `pulse` 4; `wave` 3), a family (`ticks c`, c), three
  wrong cycles (`light` 12: a return time that is not the shortest; `light` 1: a shift that agrees
  somewhere but not everywhere; `beacon` 0), a schedule with no cycle (`count`), a family of wrong
  cycles (`ticks (3 * c)`, c) and three consequences (`cycle_unique`, `cycle_twice`, `cycle_two`).
  Readings caught, each a file under `vacuity/extra/`: any return time (`not_cycle_light_twelve`),
  0 allowed (`not_cycle_beacon_zero`), "some state comes back" (`not_cycle_light_one`), shortness
  checked at minute 0 only (`cycle_light`), every state differs for a shorter shift (`cycle_light`),
  the bound `q ≤ c` (`cycle_beacon`), the longest shift (`cycle_light`). Part B: the correct
  package is p3; p1 adds `hcd : c = 2 * d` to `returns_sub` (statement-weakened, the lock); p2
  leaves the step `key` of `returns_sub` as `sorry` (sorry-hidden).
-/
namespace Cycle.Hidden
open Cycle

/-- Witness: the family theorem applies at `c = 5`. -/
-- @lesson 12-02
theorem cycle_ticks_witness : CycleOf (ticks 5) 5 :=
  cycle_ticks 5 (by decide)

/-- Witness: the family of wrong cycles applies at `c = 2`. -/
-- @lesson 12-02
theorem not_cycle_ticks_triple_witness : ¬ CycleOf (ticks (3 * 2)) 2 :=
  not_cycle_ticks_triple 2 (by decide)

/-- Witness: both hypotheses of `cycle_unique` hold at once, for `light` and 6. -/
-- @lesson 12-02
theorem cycle_unique_witness : (6 : Nat) = 6 :=
  cycle_unique light 6 6 cycle_light cycle_light

/-- Witness: the hypothesis of `cycle_twice` holds, for `pulse` and 4. -/
-- @lesson 12-02
theorem cycle_twice_witness : pulse (3 + 2 * 4) = pulse 3 :=
  cycle_twice pulse 4 cycle_pulse 3

/-- Witness: both hypotheses of `cycle_two` hold, for a light that blinks every minute. -/
-- @lesson 12-02
theorem cycle_two_witness : CycleOf (fun n => n % 2) 2 :=
  cycle_two (fun n => n % 2) (fun n => by omega) (by decide)

end Cycle.Hidden
