<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
This file is task text written by the course, not a fixture. `PR.md` and the teammate's proof are the fixture.

# Review 04: who may share

A teammate opened a pull request with one theorem: an invited user who is verified and signed in
may share a document. Read `PR.md` for their description. Then review the change the way you would review any
proof: let a tool find the problem before you read closely.

1. Run the check and read the whole report, not only its last line:

   ```
   ./prove check 04-review
   ```

2. The report names the line where each error was noticed and prints the goal Lean still had.
   Compare that with the PR description's claim that each bullet handles one condition. Then
   step through the proof in `chapters/04-the-proof-state/review/CanShare.lean`: put the cursor at
   the end of each line in turn, starting with `· apply viewRule`, and read the goal list in the
   Infoview. Or print every step:

   ```
   ./prove goals chapters/04-the-proof-state/review/CanShare.lean
   ```

   For each tactic line, ask which goal it acts on, and whether that is the goal the author meant.

3. Fix the proof inside the GAP region with the smallest change that makes each line act on the
   goal it was written for. Delete the `-- GAP` marker when you are done; the statement and the
   witness stay as they are.

4. Write a review comment of three sentences for the teammate: what goes wrong, why Lean behaves
   that way, and how to avoid the trap next time. Put it in `chapters/04-the-proof-state/NOTES.md`
   (written by `./prove notes 04`) under "04-review".

Done when: `./prove check 04-review` prints "goal met: pass". Then compare your comment with
`solutions/chapters/04-the-proof-state/review/REVIEW-ANSWER.md`.
