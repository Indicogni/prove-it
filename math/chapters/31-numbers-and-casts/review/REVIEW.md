<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
This file is task text written by the course, not a fixture. `PR.md` and the teammate's proof are the fixture.

# Review 31: average latency

A teammate opened a pull request with one theorem about the service-metrics library: one more
millisecond on every request raises the average latency by one millisecond. Read `PR.md` for their
description. Then review the change the way you would review any proof: let the tools find the
problem before you read closely.

1. Run the check and read the whole report, warnings included, not only its last line:

   ```
   ./prove check 31-review
   ```

2. Ask what each theorem rests on:

   ```
   ./prove axioms math/chapters/31-numbers-and-casts/review/AverageReview.lean
   ```

   Compare each theorem's list with what `PR.md` says, then read every statement in the file as a
   claim about all the numbers it quantifies over.

3. Fix the pull request inside the GAP regions: the helper region and the proof region are both
   yours. The statement of `average_add_count`, the witness and `average` stay as they are.
   Whatever stays in the helper region must be proved. Delete the `-- GAP` marker when you are
   done.

4. Write a review comment of three sentences for the teammate: what is wrong, which input shows
   it, and how the tools showed it. `./prove notes 31` writes
   `math/chapters/31-numbers-and-casts/NOTES.md` with one section per lesson and no section for
   this item: add a heading `## 31-review` at the end of the file yourself, and put the comment
   under it.

Done when: `./prove check 31-review` prints "goal met: pass". Then compare your comment with
`math/solutions/chapters/31-numbers-and-casts/review/REVIEW-ANSWER.md`.
