<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Checkpoint 3, Software, paper item: rubric

Grade your answers line by line. Every claim the rubric makes about the loops is checked in `PaperEvidence.lean`, next to this file: `exportAll_finishes` is part 1 in Lean, by induction on the measure, and `shipped_never` is part 2.1.

**Pass line:** at least 7 of the 10 points, including both points of 1(b).

## 1. The proof (6 points)

A model answer:

> Let the measure of a state be `total - done`, a natural number. Take a pass that does not stop the loop: then `done < total`, so the measure is at least 1. The pass adds a step to `done`, and the step is at least 1, because it is the page size when that is positive and 1 when the page size is 0. So after the pass, `done` is larger by at least 1; if it is still below `total`, the measure fell by at least 1, and if it reached or passed `total`, the measure is 0, which is still smaller than before. The pass changes neither `total` nor `page`. So every pass that the loop runs makes the measure smaller by at least 1. A natural number cannot fall below 0, so the loop runs at most `total - done` passes, counted from the start state; after that many, the measure would be 0, so `done < total` fails and the loop stops.

- (a) **1 point.** The measure is named, and it is a natural number computed from the state (`total - done`, or anything equivalent such as "the records left").
- (b) **2 points.** The decrease: a pass runs only when `done < total` (1 point), and the step is at least 1 because of the repair for page size 0 (1 point). An answer that says "done grows" without saying why it grows by at least 1 gets no point for the second half: that is exactly where the teammate's loop fails.
- (c) **1 point.** The case where `done` passes `total` in one pass is handled: the measure drops to 0 (truncating subtraction), not below.
- (d) **1 point.** The conclusion: a natural number that falls by at least 1 at every pass can fall at most as many times as its start value, so the loop stops within `total - done` passes.
- (e) **1 point.** Words, not tactics: no "by `omega`" in place of a reason, and `total` and `page` named as unchanged by a pass.

## 2. What the proof leans on (4 points)

**2.1 (1 point).** Any start state with page size 0 and `done < total`, for example `done = 0`, `total = 1`, `page = 0`. Each pass adds 0, so the measure stays at 1 and the loop never stops (`shipped_never` proves `exec k` returns `none` for every budget `k`). The sentence that fails is "the step is at least 1". Half a point for the state, half for the sentence.

**2.2 (2 points).** No. With `total = 0xFFFF_FFFF_FFFF_FFFF` (that is `2 ^ 64 - 1`) and `page = 2`, `done` takes the values 0, 2, 4, …, always even, so it never equals the odd total and stays below it. At `done = 2 ^ 64 - 2` the test `done < total` still holds, and the next pass computes `2 ^ 64 - 2 + 2`, which wraps to 0. The loop starts again from 0 and runs forever. Any total and page size where `done` jumps over the last values below `2 ^ 64` and wraps works; one point for a correct example with its reason. The sentence that fails is "after the pass, `done` is larger by at least 1": on words, a sum can be smaller than what you added to, the bug of chapter 23 (one point). An answer that only says "it might overflow" without an input gets half a point.

**2.3 (1 point).** The triple guarantees: every run that finishes, from `done = 0`, ends with `total ≤ done ≤ total + page`. Your proof guarantees: every run finishes. Together: every export from `done = 0` finishes, and then has written every record and asked for at most one page past the end. That is total correctness (lesson 22-03); either half alone is partial.

## Lessons to revisit

- Part 1, (a) to (d): 22-03 (the "deeper" fold on measures), 09-03 (`termination_by` and what gets smaller), 08-01 (induction, which is what the measure argument is underneath).
- 2.1: 22-03 (a loop that never stops), the review of this checkpoint.
- 2.2: 23-01 (wrap), 23-02 (find the overflow), 23-04 (repairs that never compute a wrapping value).
- 2.3: 22-02 (what a triple says), 22-03.
