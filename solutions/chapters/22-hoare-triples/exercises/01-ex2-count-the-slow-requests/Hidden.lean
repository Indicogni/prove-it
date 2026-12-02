-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace SlowCount.Hidden

-- Another batch: a lookup table built for `latencies` cannot answer it.
-- @lesson 22-01
theorem other_batch : exec 20 countSlow { arr := [700, 20, 501, 499], limit := 500, i := 0, count := 0 }
    = some { arr := [700, 20, 501, 499], limit := 500, i := 4, count := 2 } := by
  decide

-- A limit of 0: every request with a positive latency is slow.
-- @lesson 22-01
theorem limit_zero : exec 20 countSlow { arr := latencies, limit := 0, i := 0, count := 0 }
    = some { arr := latencies, limit := 0, i := 5, count := 5 } := by
  decide

-- Eight cells under a budget of 30.
-- @lesson 22-01
theorem eight_cells : exec 30 countSlow { arr := [1, 2, 3, 4, 5, 6, 7, 8], limit := 4, i := 0, count := 0 }
    = some { arr := [1, 2, 3, 4, 5, 6, 7, 8], limit := 4, i := 8, count := 4 } := by
  decide

-- The shape: a set-up, then one while loop, and the loop does the work. Runs alone cannot ask
-- for this: a program of unrolled `Cmd.ite` steps, nested as a balanced tree of `Cmd.seq`, is
-- only about eight levels deep, and the budget bounds depth, so it finishes every run above.
-- Here the loop by itself, from a reset state, makes 25 passes over a 25-cell batch.
-- @lesson 22-01
def batch25 : List Nat :=
  [120, 950, 500, 1300, 610, 80, 501, 499, 2200, 45, 700, 330, 1000, 15, 640, 520, 90, 480, 1750,
    260, 505, 60, 900, 410, 3000]

-- @lesson 22-01
theorem loop_does_the_work : ∃ init t body, countSlow = Cmd.seq init (Cmd.loop t body) ∧
    exec 40 (Cmd.loop t body) { arr := batch25, limit := 500, i := 0, count := 0 }
      = some { arr := batch25, limit := 500, i := 25, count := 13 } :=
  ⟨_, _, _, rfl, by decide⟩

end SlowCount.Hidden
