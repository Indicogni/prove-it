<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 25-mx · Why the solution works

The item is a refinement in miniature: the log of runs is the implementation, the list of events is the model, `expand` is the abstraction function, and `Rle.push` must match appending one event. `expand_push` is the commuting square for that one operation (25-01), and `expand_pushAll` glues the squares into a theorem about every batch, the way `view_run` did for the write log.

`expand_push` needs no induction on the log: `Rle.push` touches only the newest run, and `expand` puts the newest run last, so after `cases` on the log and a split on whether the code repeats, both sides unfold. The case of a repeated code is stuck on a fact about `run`: one more copy goes at the end, `run v (n + 1) = run v n ++ [v]`. The definition of `run` adds the new copy at the front, so this needs its own induction on `n` (chapter 08), stated in `helpers` as `run_succ`. The other case is an equation between appends, which `simp` closes.

`push_inv` needs no induction either, but it needs two levels of cases: the invariant is defined by looking at the first two runs, so the proof splits a log into empty, one run, and two runs followed by the rest, and in each case splits on whether the code repeats; `grind` with the definition of `Rle.Inv` closes each one.

`expand_pushAll` is an induction on the batch, and the log must change from step to step: after the first event the rest of the batch is recorded on `r.push x`, not on `r`. So the induction generalizes `r` (08-04); without `generalizing r` the induction hypothesis speaks about the starting log only and cannot be used. The step is `expand_push` followed by an append law.

The invariant plays no part in the two equations: `expand_push` holds for every list of pairs, including ones with a count of 0. `Rle.Inv` matters for a different promise, that the encoding is canonical (each list of events has one well-formed log), which this item does not prove.
