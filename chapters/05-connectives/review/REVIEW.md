<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
This file is task text written by the course, not a fixture. `PR.md` and the teammate's proof are the fixture.

# Review 05: the deletion guard

A teammate opened a pull request with one theorem: a suspended user may not delete a document.
Read `PR.md` for their description. Then review the change the way you would review any proof:
let a tool find the problem before you read closely.

1. Run the check and read the whole report, not only its last line:

   ```
   ./prove check 05-review
   ```

2. The report shows what Lean says is still open. Compare it with what the PR description claims.
   Put the cursor at the end of the line `apply suspendRule` in
   `chapters/05-connectives/review/NoDeleteWhenSuspended.lean` and count the goals in the
   Infoview, or run `./prove goals chapters/05-connectives/review/NoDeleteWhenSuspended.lean`.

3. Fix the proof inside the GAP region. Keep the teammate's first two lines if they are right.
   Delete the `-- GAP` marker when you are done; the statement and the witness stay as they are.

4. Write a review comment of three sentences for the teammate: what goes wrong, why Lean behaves
   that way, and how to avoid the trap next time. Put it in `chapters/05-connectives/NOTES.md` (written by `./prove notes 05`) under "05-review".

Done when: `./prove check 05-review` prints "goal met: pass". Then compare your comment with
`solutions/chapters/05-connectives/review/REVIEW-ANSWER.md`.
