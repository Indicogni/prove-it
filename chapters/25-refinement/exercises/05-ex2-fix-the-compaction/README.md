---
id: 25-05-ex2
tier: core
minutes: 8
lesson: 25-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Fix the compaction

`Imp` keeps every write in an array, oldest first, and a delete appends a tombstone (`none`). Its compaction, the teammate's version quoted in the doc comment of `Imp.compact`, answered `found 2` where the model answered `missing`. Write the compaction again.

1. In GAP `s1`, write the body of `Imp.compact`. When it is done, the log must hold at most one entry for each key, and every read must answer as it did before the compaction.
2. This item practises folds: write it with list functions (`s.log.toList`, `List.reverse`, `List.foldl`, `List.filter`, `List.toArray`), not with loops, so the `for` loops and `:=` reassignments of the teammate's version are refused here, and so is `!=`: to test that two keys differ, write `!(a = b)`. A `for` loop that builds up a value becomes a `foldl`: the loop's variable is the fold's accumulator, its starting value is the fold's starting value, and the loop body is the function the fold applies. In shape, `let mut acc := start; for e in xs do acc := f acc e` becomes `xs.foldl f start`.
3. Decide the order of the work before you write it. A tombstone hides every older write to its key, so ask when it is safe to drop one.
4. Run `./prove check 25-05-ex2`. Hidden checks replay the shrunk sequence, try a few sequences aimed at compaction (two writes to one key, a compaction twice in a row, a write after a delete, keys other than `a` and `b`, keys where one is the start of another), check that each key appears at most once after a compaction, and run the lesson's oracle on 1000 sequences of each length from 4 to 10. A failed check prints the expression that came out `false`.

The checks run your definition; they prove nothing about it. EXPLAIN IT asks what that means for your compaction.

File: `chapters/25-refinement/exercises/05-ex2-fix-the-compaction/FixCompaction.lean`

Done when: `./prove check 25-05-ex2` prints "goal met: pass".
