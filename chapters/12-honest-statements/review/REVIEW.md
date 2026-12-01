<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
This file is task text written by the course, not a fixture. `PR.md` and the teammate's file are the fixture.

# Review 12: the transfer fee

A teammate opened a pull request with a specification for the 5 % transfer fee, `spec`, and its proof, `spec_ref`. Read `PR.md` for their description. Then review it the way lesson 12-01 taught: a proof is only as good as its statement, so judge the statement by the wrong answers it rejects, and let a tool find the problem before you read closely.

The teammate's statement and proof sit in two GAP regions marked `-- @shipped`: they are the teammate's text, and the GAP markers say that you have not judged them yet.

1. Run the check and read the whole report, not only its last line:

   ```
   ./prove check 12-review
   ```

   The report runs the statement against wrong versions of `fee` that the course wrote, and names each one the statement still accepts by its author's one-line description.

2. Run the systematic wrong versions on the teammate's own sample amounts:

   ```
   ./prove mutate chapters/12-honest-statements/review/FeeSpec.lean --spec spec --impl fee
   ```

   For each survivor, compute it by hand on one amount from `inputs`, and decide whether a customer would notice.

3. Write the half of the specification that is missing, inside region `s1`: what the fee must be at least, as well as at most. Keep the statement in the shape `∀ a : Nat, …`, with `+`, `*`, `≤` and `<` only; `/` and `%` are refused here, so the statement says what the fee must satisfy, not how to compute it. Check that `spec_ref`'s proof still goes through, and delete both `-- GAP` markers.

4. Write a review comment of three sentences for the teammate: what the statement lets through, why "it can never overcharge" is not the whole requirement, and how to catch this next time. Put it in `chapters/12-honest-statements/NOTES.md` (written by `./prove notes 12`) under "12-review".

Done when: `./prove check 12-review` prints "goal met: pass". Then compare your comment with `solutions/chapters/12-honest-statements/review/REVIEW-ANSWER.md`.
