<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
This file is task text written by the course, not a fixture. `PR.md` and the teammate's proof are the fixture.

# Review 11: the bucket that never overflows

A teammate opened a pull request for the rate limiter: after any list of refills, a token bucket
that started within its cap is still within it. Read `PR.md` for their description. Then review
the change the way you would review any proof: let a tool find the problem before you read
closely.

1. Run the check and read the whole report, not only its last line:

   ```
   ./prove check 11-review
   ```

   Note every warning, and the declaration each one is attached to.

2. Ask which theorems rest on something unproved. Run

   ```
   ./prove axioms chapters/11-stuck/review/TokenRefill.lean
   ```

   It prints, for each theorem, the axioms its proof rests on, as `#print axioms` does. Compare
   what it says about the main theorem with the warnings from step 1, and with the PR
   description.

3. Fix the proof inside the GAP region of `refill_le`, in
   `chapters/11-stuck/review/TokenRefill.lean`. Keep the teammate's lines that are right. Delete
   the `-- GAP` marker when you are done; the statements, `refillAll_le`'s proof and the witness
   stay as they are.

4. Write a review comment of three sentences for the teammate: what is unproved, why the build
   and the main theorem did not show it, and what to run before saying "done" next time. Put it in
   `chapters/11-stuck/NOTES.md` (written by `./prove notes 11`) under "11-review".

Done when: `./prove check 11-review` prints "goal met: pass". Then compare your comment with
`solutions/chapters/11-stuck/review/REVIEW-ANSWER.md`.
