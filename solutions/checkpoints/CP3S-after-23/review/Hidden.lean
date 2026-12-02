-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-! Maintainer notes moved from the shipped `checkpoints/CP3S-after-23/review/check.toml` (answer-leak lint).
  Maintainer notes (not learner text). CP3-S review (AUTHORING §7.11): one flaw, a loop that never
  stops for an input its precondition allows. With `page = 0` a pass of `exportAll` leaves the state
  unchanged, so no run from such a state finishes, for any budget. `export_complete` is still true
  and its proof (invariant `done ≤ total + page`) is correct: a triple speaks only about runs that finish (22-03, "A loop that never
  stops"), so it says nothing about the page size 0. The pull request reads the triple as "the
  export always finishes" and blames the budget for the failed acceptance check. Starter: the
  ticket's `export_finishes` is the course's GAP, so `expect` names its `sorry`. The fix changes the
  loop so that every pass makes progress (the reference counts a page size of 0 as 1); then
  `export_finishes` closes by `decide`, and the teammate's proof of `export_complete` needs one `split`
  in the step, because `wp` of the repaired assignment holds an `if` that `omega` does not open.
  Graded as a learner definition (§5.1 kind 6) by the locked `export_complete` and
  `export_finishes`, the `#guard`s below (pages of 1, 2, 3 and one larger than the export keep
  their old behaviour, overshoot included; a page size of 0 finishes with nothing to write and above
  the ticket's bound of 4 records, so a fix tailored to the ticket fails) and the witness. Wrong fixes the walk tried: a loop condition that also requires
  `0 < page` stops at once with nothing written, so `export_complete` cannot be proved; a loop that
  jumps `done` to `total` fails the first `#guard`; a step that counts 0 as 1 only below 4 records
  fails the run of 9 records; a step that also bumps page size 1 fails the run with page 1. Interleaves 22-01 (`exec` and its budget: `none`
  means the budget ran out), 22-03 (partial correctness, a measure), 09-03 (termination), 10-02
  (`decide` on a closed claim), 12-02 (a statement that holds vacuously).
-/
namespace PagedExport.Hidden
open PagedExport

-- @lesson 22-01
#guard exec 20 exportAll { done := 0, total := 5, page := 2 } == some { done := 6, total := 5, page := 2 }

-- @lesson 22-01
#guard exec 20 exportAll { done := 0, total := 9, page := 3 } == some { done := 9, total := 9, page := 3 }

-- @lesson 22-01
#guard exec 20 exportAll { done := 7, total := 4, page := 2 } == some { done := 7, total := 4, page := 2 }

-- @lesson 22-01
#guard exec 20 exportAll { done := 0, total := 3, page := 1 } == some { done := 3, total := 3, page := 1 }

-- @lesson 22-01
#guard exec 20 exportAll { done := 0, total := 3, page := 50 } == some { done := 50, total := 3, page := 50 }

-- @lesson 22-03
#guard exec 20 exportAll { done := 0, total := 0, page := 0 } == some { done := 0, total := 0, page := 0 }

-- @lesson 22-03
#guard exec 20 exportAll { done := 0, total := 9, page := 0 } == some { done := 9, total := 9, page := 0 }

/-- Witness: an export of 5 records in pages of 2 meets the precondition, and its run finishes
with 6 records asked for, one page past the end at most. -/
-- @lesson 22-02
theorem export_complete_witness :
    ({ done := 6, total := 5, page := 2 } : Export).total ≤ ({ done := 6, total := 5, page := 2 } : Export).done ∧
      ({ done := 6, total := 5, page := 2 } : Export).done
        ≤ ({ done := 6, total := 5, page := 2 } : Export).total + ({ done := 6, total := 5, page := 2 } : Export).page :=
  export_complete.holds 20 { done := 0, total := 5, page := 2 } { done := 6, total := 5, page := 2 } rfl
    (by decide)

end PagedExport.Hidden
