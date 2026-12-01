<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
This file is task text written by the course, not a fixture. `PR.md` and the teammate's proof are the fixture.

# Review 10: the rate-limit ceiling

A teammate opened a pull request with one theorem: no customer tier gets more than 1000 requests a
minute. Read `PR.md` for their description. Then review the change the way you would review any
proof: let a tool find the problem before you read closely.

1. Run the check and read the whole report, not only its last line:

   ```
   ./prove check 10-review
   ```

   As shipped, the report shows the file in its starter state. Delete the `-- GAP` marker at the
   end of the teammate's line and run the check again: now every check runs on their proof.

2. Run `./prove axioms chapters/10-automation/review/RateTable.lean`. Compare the axiom list with
   the three standard axioms, and with what the PR description says the proof covers.

3. Fix the proof inside the GAP region, with tactics the course has taught. A proof that checks
   one tier at a time will stop where the teammate's `decide` stopped; prove the bound for every
   `t` instead. Leave the statement and `rateLimit` as they are. Delete the `-- GAP` marker when
   you are done.

4. Write a review comment of three sentences for the teammate: what the proof trusts, why the
   course's grader refuses it, and how to prove the bound instead. `./prove notes 10` writes
   `chapters/10-automation/NOTES.md` with one section per lesson and no section for this item:
   add a heading `## 10-review` at the end of the file yourself, and put the comment under it.

Done when: `./prove check 10-review` prints "goal met: pass". Then compare your comment with
`solutions/chapters/10-automation/review/REVIEW-ANSWER.md`.
