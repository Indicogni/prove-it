<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
This file is task text written by the course, not a fixture. `PR.md` and the teammate's code in `BudgetGuard.lean` are the fixture.

# Review 22: the budget guard

A teammate opened a pull request that changes the charging loop and keeps its safety proof. Read
`PR.md` for their description. Then review the change the way you would review any proof: let a
tool find the problem before you read closely.

1. Run the check and read the whole report, not only its last line:

   ```
   ./prove check 22-review
   ```

2. The failing line is the team's acceptance run, `spend_witness`, below the GAP region. Read the
   proposition Lean says is false. Which program does it run? Which program did the acceptance
   run mean to run, and where does the other one come from? Then decide whether the teammate's
   explanation in `PR.md` (too little fuel) fits what you see. Lesson 22-01 is the place to check
   what `exec` returns when the budget is too small.

3. Fix the teammate's theorem inside the GAP region, header included: the region starts at the
   theorem's first line, so the statement is yours to correct. Keep the precondition and the
   postcondition as they are. Delete the `-- GAP` marker when you are done; the acceptance run
   stays as it is.

4. Write a review comment of three sentences for the teammate: what goes wrong, why the proof
   built anyway, and how to avoid the trap next time. Put it in
   `chapters/22-hoare-triples/NOTES.md` (written by `./prove notes 22`) under "22-review".

Done when: `./prove check 22-review` prints "goal met: pass". Then compare your comment with
`solutions/chapters/22-hoare-triples/review/REVIEW-ANSWER.md`.
