<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
This file is task text written by the course, not a fixture. `PR.md` and the teammate's proof are the fixture.

# Review 07: the rewrite that stopped one step short

A teammate opened a pull request with one optimiser rule, `0 * e ⇒ 0`, and its soundness proof.
Read `PR.md` for their description. Then review the change the way you would review any proof:
let a tool find the problem before you read closely.

1. Run the check and read the whole report, not only its last line:

   ```
   ./prove check 07-review
   ```

2. The report shows what Lean says is still open, and where. Compare it with what the PR
   description claims about the end of the proof. Put the cursor at the end of the line
   `rw [Nat.mul_comm]` in `chapters/07-equality/review/ZeroTimesAnything.lean` and read the goal
   in the Infoview, or run
   `./prove goals chapters/07-equality/review/ZeroTimesAnything.lean`.

3. Fix the proof inside the GAP region. Keep the teammate's rewrite if it is right. Delete the
   `-- GAP` marker when you are done; the statement and the `show` line stay as they are.

4. Write a review comment of three sentences for the teammate: what goes wrong, why Lean behaves
   that way, and how to avoid the trap next time. Put it in `chapters/07-equality/NOTES.md`
   (written by `./prove notes 07`) under "07-review".

Done when: `./prove check 07-review` prints "goal met: pass". Then compare your comment with
`solutions/chapters/07-equality/review/REVIEW-ANSWER.md`.
