---
id: 22-01-ex2
tier: core
minutes: 8
lesson: 22-01
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Count the slow requests

A monitoring job reads a batch of request latencies, in milliseconds, and counts the requests slower than a limit. The state is a `Slow` with four fields: the batch `arr`, the `limit`, an index `i` and the `count` so far.

1. Open `chapters/22-hoare-triples/exercises/01-ex2-count-the-slow-requests/SlowCount.lean`.
2. In GAP `s1`, write `countSlow` as a `Cmd Slow`: a set-up followed by one while loop, `Cmd.seq` of an assignment and a `Cmd.loop`. First set `i` and `count` to 0 in one assignment. Then loop while `i` is below the length of `arr`: if the latency in cell `i` (`readAt s.arr s.i`) is above `limit`, add one to `count`; then add one to `i`. "Above" means strictly greater. Write each constructor in full (`Cmd.loop`, not `.loop`).
3. Prove the four locked runs in GAPs `g1` to `g4`, the way lesson 22-01 runs a closed program inside a proof. Three of them finish with a budget of 20. `run_short` claims that a budget of 5 is too small for five passes.
4. Delete each `sorry` and its `-- GAP` marker; leave the lines that start with `-- >>>` and `-- <<<` as they are.

The hidden checks look at the program's shape as well as its runs: it must be a set-up followed by one `Cmd.loop`, and the loop itself must do the work. A chain of `Cmd.ite` steps copied out by hand can pass every run above, because the budget bounds depth, not the number of steps, so the runs alone cannot tell it from a loop.

The math variant of this exercise is `22-01-ex2m`; do either one.

Done when: `./prove check 22-01-ex2` prints "goal met: pass".
