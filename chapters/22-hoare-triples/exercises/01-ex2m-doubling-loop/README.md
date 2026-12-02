---
id: 22-01-ex2m
tier: core
minutes: 8
lesson: 22-01
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The doubling loop

Two to the power `n` is 1 doubled `n` times. Write that as a while loop in the tiny language of lesson 22-01, over a state `PowState` with three fields: the exponent `n`, a counter `i` and the running power `p`.

1. Open `chapters/22-hoare-triples/exercises/01-ex2m-doubling-loop/Doubling.lean`.
2. In GAP `s1`, write `doubling` as a `Cmd PowState`: a set-up followed by one while loop, `Cmd.seq` of an assignment and a `Cmd.loop`. First set `i` to 0 and `p` to 1 in one assignment. Then loop while `i < n`; each pass doubles `p` and adds one to `i`. One `Cmd.assign` may set both fields at once: every right-hand side reads the state before the assignment. Write each constructor in full (`Cmd.loop`, not `.loop`).
3. Prove the four locked runs in GAPs `g1` to `g4`. They are closed claims, so Lean can run the program inside the proof. The statements write 1024 as a numeral, because `^` is not part of this course's language yet. `run_three` starts from a state left over from an earlier run, and `run_short` claims that a budget of 5 is too small for ten passes.
4. Delete each `sorry` and its `-- GAP` marker; leave the lines that start with `-- >>>` and `-- <<<` as they are.

The hidden checks look at the program's shape as well as its runs: it must be a set-up followed by one `Cmd.loop`, and the loop itself must do the work. A chain of `Cmd.ite` steps copied out by hand can pass every run above, because the budget bounds depth, not the number of steps, so the runs alone cannot tell it from a loop.

The code variant of this exercise is `22-01-ex2`; do either one.

Done when: `./prove check 22-01-ex2m` prints "goal met: pass".
