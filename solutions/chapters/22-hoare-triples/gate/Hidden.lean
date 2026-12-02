-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace Peak.Hidden

/-- The batch of the README, as a start state. The starting `i` and `m` are leftovers: `peak`
sets both before the loop. -/
def start (xs : List Nat) : PeakState := { arr := xs, i := 7, m := 999 }

-- A batch of one timing: the loop body never runs.
-- @lesson 22-03
#guard (exec 100 peak (start [250])).map (·.m) == some 250

-- The peak comes first: no later cell replaces it.
-- @lesson 22-03
#guard (exec 100 peak (start [900, 120, 340, 95])).map (·.m) == some 900

-- The peak comes last: the final pass must still run.
-- @lesson 22-04
#guard (exec 100 peak (start [120, 340, 95, 410])).map (·.m) == some 410

-- The peak appears twice.
-- @lesson 22-03
#guard (exec 100 peak (start [70, 410, 410, 3])).map (·.m) == some 410

-- The loop stops with i at the length of the batch.
-- @lesson 22-03
#guard (exec 100 peak (start [120, 340, 95, 410, 220])).map (·.i) == some 5

-- Too small a budget: no final state, not a wrong one.
-- @lesson 22-01
#guard exec 3 peak (start [120, 340, 95, 410, 220]) == none

/-- Witness: `peak_correct` applied to one finished run on the README's batch. The start state
meets the precondition and the run finishes, so the triple is not true only because no run of
`peak` starts in a state that meets it. -/
-- @lesson 22-03
theorem peak_run_witness : IsMaxOf batch 410 :=
  peak_correct.holds 100 (start batch)
    { arr := [120, 340, 95, 410, 220], i := 5, m := 410 } (by decide) (by decide)

end Peak.Hidden
