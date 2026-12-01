<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
This file is task text written by the course, not a fixture. `PR.md` and the teammate's proof are the fixture.

# Checkpoint 1 review: seven requests from window 1 on

A teammate opened a pull request with one theorem about the rate limiter: from window 1 on, a
client may send at least seven requests per window. Read `PR.md` for their description. Then
review the change the way you would review any proof: let the tools find the problem before you
read closely.

1. Run the check and read the whole report, warnings included, not only its last line. The
   checkpoint check is not in the grader yet (`../README.md`, "How to check today"), so check a
   copy for now:

   ```
   ./prove my-proofs init
   cp checkpoints/CP1-after-07/review/QuotaWindows.lean my-proofs/
   ./prove check my-proofs/QuotaWindows.lean
   ```

   Once the checkpoint check lands, `./prove check checkpoints/CP1-after-07/review` runs it in
   place.

2. Ask what the proof rests on. Run `./prove axioms checkpoints/CP1-after-07/review/QuotaWindows.lean`
   and compare what the report and the axiom list say with what `PR.md` claims.

3. Fix the pull request inside the GAP regions: the helper region and the proof region are both
   yours. The statement, the witness and `quota` stay as they are. Two limits apply at this
   checkpoint. Whatever stays in the helper region must be proved. And lines you write yourself
   cannot use `+`, `-`, `<` or `≤` yet: the course has not registered these symbols for learner
   lines, so the check refuses them with "is not part of the course yet", even though you have
   used them since chapter 01. Delete the `-- GAP` marker when you are done.

4. Write a review comment of three sentences for the teammate: what is wrong, how the tools
   showed it, and how to avoid it next time. Write it in your own notes, not in the fixture.

Done when: `./prove check checkpoints/CP1-after-07/review` prints "goal met: pass". That command
does not grade yet; until it does, a copy that `./prove check` passes with no `sorry` is as far
as a local run goes. Then compare your comment with
`solutions/checkpoints/CP1-after-07/review/REVIEW-ANSWER.md`.
