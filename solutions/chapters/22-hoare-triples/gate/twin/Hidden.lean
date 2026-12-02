-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace FirstMatch.Hidden

/-- A start state. The starting `i` is a leftover: `findIdx` sets it before the loop. -/
def start (xs : List Nat) (key : Nat) : FindState := { arr := xs, key := key, i := 9 }

-- The ID sits in the first cell: the loop body never runs.
-- @lesson 22-03
#guard (exec 100 findIdx (start [3, 7, 3] 3)).map (·.i) == some 0

-- The ID appears twice: the search stops at the first one.
-- @lesson 22-04
#guard (exec 100 findIdx (start [7, 3, 9, 3] 3)).map (·.i) == some 1

-- The ID sits in the last cell.
-- @lesson 22-03
#guard (exec 100 findIdx (start [7, 9, 3] 3)).map (·.i) == some 2

-- The ID is absent: the index ends at the length of the log.
-- @lesson 22-04
#guard (exec 100 findIdx (start [7, 9] 3)).map (·.i) == some 2

-- An empty log, and an ID of 0, the value readAt returns past the end.
-- @lesson 22-04
#guard (exec 100 findIdx (start [] 0)).map (·.i) == some 0

-- Too small a budget: no final state, not a wrong one.
-- @lesson 22-01
#guard exec 2 findIdx (start [7, 9, 3] 3) == none

/-- Witness: `findIdx_correct` applied to one finished run that finds the ID. -/
-- @lesson 22-03
theorem findIdx_run_witness : IsFirstMatch requestLog 3 1 :=
  findIdx_correct.holds 100 (start requestLog 3) { arr := requestLog, key := 3, i := 1 }
    trivial (by decide)

/-- Witness: `findIdx_correct` applied to one finished run where the ID is absent. -/
-- @lesson 22-04
theorem findIdx_absent_witness : IsFirstMatch quietLog 3 2 :=
  findIdx_correct.holds 100 (start quietLog 3) { arr := quietLog, key := 3, i := 2 }
    trivial (by decide)

end FirstMatch.Hidden
