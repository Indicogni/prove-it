<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
This file is task text written by the course, not a fixture. `PR.md` and the teammate's proof are the fixture.

# Review 09: the retry period

A teammate opened a pull request with one theorem: the gcd of the two retry periods, 21 and 14
minutes, is 7. Read `PR.md` for their description. Then review the change the way you would review
any proof: let a tool find the problem before you read closely.

1. Run the check and read the whole report, not only its last line:

   ```
   ./prove check 09-review
   ```

2. The report names a line and a message. Read the two types in the message: what Lean was given,
   and what it expected. Compare them with the PR's claim that Lean "only has to compute the left
   side". The `#guard` line above the theorem passes. Why can a `#guard` compute `gcdSub 21 14`
   when the proof cannot? Lesson 09-03 has the answer; look at how `gcdSub` is defined.

3. Fix the proof inside the GAP region of
   `chapters/09-recursion-and-specs/review/RetryPeriod.lean`. Keep the statement and `gcdSub`
   exactly as they are. Delete the `-- GAP` marker when you are done.

4. Write a review comment of three sentences for the teammate: what goes wrong, why Lean behaves
   that way, and how to avoid the trap next time. Put it in
   `chapters/09-recursion-and-specs/NOTES.md` (written by `./prove notes 09`) under "09-review".

Done when: `./prove check 09-review` prints "goal met: pass". Then compare your comment with
`solutions/chapters/09-recursion-and-specs/review/REVIEW-ANSWER.md`.
