<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
This file is task text written by the course, not a fixture. `PR.md` and the teammate's proof are the fixture.

# Review 34: the flag-word groups

A teammate opened a pull request with one theorem: the groups of 64-bit flag words, sorted by how
many flags are on, add up to every flag word. Read `PR.md` for their description. Then review the
change the way you would review any proof: let a tool find the problem before you read closely.

1. Run the check and read the whole report, not only its last line:

   ```
   ./prove check 34-review
   ```

   As shipped, the report shows the file in its starter state, with an advice line about the
   teammate's tactic. Delete the `-- GAP` marker at the end of the teammate's line and run the
   check again: now every check runs on their proof.

2. Run `./prove axioms math/chapters/34-combinatorics/review/FlagWord.lean`. Compare the axiom list
   with the three standard axioms, and with what the PR description says the proof checks.

3. Test the PR's other claim: put `decide` in place of the teammate's line and run the check.
   Lesson 34-05 showed where `decide` stops; which of its limits is this? (Afterwards,
   `math/chapters/34-combinatorics/demos/RowSumDecide.lean` records what `decide` does on two rows.)

4. Fix the proof inside the GAP region. You do not need a bigger computation: the statement is one
   row of a law you met in lesson 34-05, and Mathlib has that law for every row (its card is in
   `math/chapters/34-combinatorics/demos/ChooseLemmas.lean`). Leave the statement as it is, and
   delete the `-- GAP` marker when you are done.

5. Write a review comment of three sentences for the teammate: what the proof trusts, why the
   course's grader refuses it, and how to prove the claim instead. `./prove notes 34` writes
   `math/chapters/34-combinatorics/NOTES.md` with one section per lesson and no section for this
   item: add a heading `## 34-review` at the end of the file yourself, and put the comment under
   it.

Done when: `./prove check 34-review` prints "goal met: pass". Then compare your comment with
`math/solutions/chapters/34-combinatorics/review/REVIEW-ANSWER.md`.
