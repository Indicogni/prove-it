---
id: 12-04-ex2
tier: core
minutes: 8
lesson: 12-04
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Minutes and seconds

`toMinSec` turns a number of seconds into whole minutes and the seconds left over: 90 becomes `(1, 30)`. For a pair `p`, `p.1` is its first part and `p.2` its second. Write the statement every correct splitter must meet, so that each wrong version fails it.

1. In GAP `s1`, write `spec f`: for every `s`, the pair `f s` is `s` written as minutes and seconds. Start with the teammate's clause from the lesson, `60 * (f s).1 + (f s).2 = s`. Say what the pair must satisfy, not how to compute it: `/` and `%` are refused in `spec` in this exercise, because a copy of `toMinSec`'s code would otherwise pass as a statement.
2. In GAP `g1`, prove `spec toMinSec`: `intro s`, `unfold toMinSec`, then `omega`.
3. Run `./prove check 12-04-ex2`. With the teammate's clause alone, one wrong version survives, and the check names it in a teammate's words. Add the clause that rejects it, and run the check again.
4. Explore on your own: `./prove mutate chapters/12-honest-statements/exercises/04-ex2-minutes-and-seconds/MinSec.lean --spec spec --impl toMinSec` makes one-line changes to the code of `toMinSec` and decides your statement on each, over the list `inputs` in the file (`./prove check` uses a hidden list of its own). The report names each change and whether your statement killed it. A survivor is a wrong version your statement accepts, or a change that does not change what the function computes. A clean report is not a pass: the one-line changes never produce `(0, s)`, the teammate's mistake, because that is a hand mutant. Only `./prove check`, which runs the hand mutants too, decides the exercise.

File: `chapters/12-honest-statements/exercises/04-ex2-minutes-and-seconds/MinSec.lean`

Done when: `./prove check 12-04-ex2` prints "goal met: pass".
