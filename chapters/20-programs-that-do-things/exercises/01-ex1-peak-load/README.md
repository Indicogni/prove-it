---
id: 20-01-ex1
tier: warm-up
minutes: 5
lesson: 20-01
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Peak load

A monitor samples a web service once a second and records how many requests it served in that second. `peakLoad samples` should return the highest sample, or 0 when the array is empty. The loop is supplied: `best` starts at 0, the `for` line visits each sample `x`, and `return best` hands back the loop's last state. You write the one line each pass runs.

1. Decide what one pass must do with `x` so that, when the pass ends, `best` is the largest sample seen so far.
2. Write it as one line in the GAP, with `if … then` and `best := …` (read "best becomes …"). An `if` with no `else` inside `do` runs its step only when the test holds. `max` is not part of the course yet, so the check refuses `best := max best x`.
3. Delete the `sorry` and its `-- GAP` marker; leave the lines that start with `-- >>>` and `-- <<<` as they are.

To try it, add `#eval peakLoad #[3, 9, 4]` below `peakLoad`, read the answer in the editor, and delete the line before you run the check. The hidden checks run `peakLoad` on five arrays: an empty one, one with the peak in the middle, one with a single sample, and two with repeated values.

The file is `chapters/20-programs-that-do-things/exercises/01-ex1-peak-load/PeakLoad.lean`.

Done when: `./prove check 20-01-ex1` prints "goal met: pass".
