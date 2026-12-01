<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
This file is task text written by the course, not a fixture. `PR.md` and the proof in `BatchLog.lean` are the fixture.

# Review 08: the batch flattener

The team's coding agent opened a pull request with one theorem: the batch flattener loses no
event. Read `PR.md` for its description. Then review the change the way you would review any
proof: let a tool find the problem before you read closely.

1. Run the check and read the whole report, not only its last line:

   ```
   ./prove check 08-review
   ```

   Which case does Lean say is unfinished, and what is the goal it leaves? Compare it with the
   description's "an equation about the buffer that holds because the loop starts empty".

2. Put the cursor at the end of the `rw [flushLoop, ih (append buf b), …]` line in
   `chapters/08-induction/review/BatchLog.lean`, or run
   `./prove goals chapters/08-induction/review/BatchLog.lean`, and read `ih` and `h0` next to the
   goals. Which buffer does the step need the hypothesis for, and which buffers does the
   hypothesis cover? Is the leftover goal true for that buffer? Lesson 08-04 is the one to reread
   if the answer is not clear.

3. Fix the proof inside the GAP region. Change as little as the flaw needs: the statement of
   `flush_length` and the definitions stay as they are. The `-- GAP` marker sits on the last line
   of the region and does not mark the flaw. Delete the marker when you are done.

4. Write a review comment of three sentences for the pull request: what goes wrong, why Lean
   behaves that way, and how to avoid the trap next time. Put it in
   `chapters/08-induction/NOTES.md` (written by `./prove notes 08`) under "08-review".

Done when: `./prove check 08-review` prints "goal met: pass". Then compare your comment with
`solutions/chapters/08-induction/review/REVIEW-ANSWER.md`.
