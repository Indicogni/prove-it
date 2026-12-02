-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace Doubling.Hidden

-- Two to the power 1: one pass.
-- @lesson 22-01
theorem run_one : exec 20 doubling { n := 1, i := 0, p := 0 } = some { n := 1, i := 1, p := 2 } := by
  decide

-- Two to the power 5, from a leftover state.
-- @lesson 22-01
theorem run_five : exec 20 doubling { n := 5, i := 9, p := 3 } = some { n := 5, i := 5, p := 32 } := by
  decide

-- Two to the power 7: a lookup of the four locked runs cannot answer it.
-- @lesson 22-01
theorem run_seven : exec 20 doubling { n := 7, i := 0, p := 0 } = some { n := 7, i := 7, p := 128 } := by
  decide

-- The shape: a set-up, then one while loop, and the loop does the work. Runs alone cannot ask
-- for this: a program of unrolled `Cmd.ite` steps, nested as a balanced tree of `Cmd.seq`, is
-- only about eight levels deep, and the budget bounds depth, so it finishes every run above.
-- Here the loop by itself, from i = 0 and p = 1, makes 25 passes.
-- @lesson 22-01
theorem loop_does_the_work : ∃ init t body, doubling = Cmd.seq init (Cmd.loop t body) ∧
    exec 40 (Cmd.loop t body) { n := 25, i := 0, p := 1 } = some { n := 25, i := 25, p := 33554432 } :=
  ⟨_, _, _, rfl, by decide⟩

end Doubling.Hidden
