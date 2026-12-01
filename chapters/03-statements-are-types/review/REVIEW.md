<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
This file is task text written by the course, not a fixture. `PR.md` and the teammate's proof are the fixture.

# Review 03: the success-code guard

A teammate opened a pull request (a proposed change to shared code, sent for review) with one
theorem: every status code the HTTP client accepts is a success code. Read `PR.md` for their
description; the "CI" it mentions is the automatic checks a project runs on every change. If you
come from mathematics, read it as a colleague's note that claims a lemma, where the "proof" is
`#eval` printing `true`. Then review the change the way you would review any proof: let a tool
find the problem before you read closely.

1. Run the check and read the whole report, not only its last line:

   ```
   ./prove check 03-review
   ```

2. Compare what Lean says with what the PR description claims. The report quotes Lean's message
   in full. Read what it says the teammate's `okCodesCheck` is, what the theorem expects in its
   place, and the sort of each.

3. Fix the proof inside the GAP region of
   `chapters/03-statements-are-types/review/SuccessCodes.lean`. Delete the `-- GAP` marker when you
   are done; the statement and the definitions stay as they are.

4. Write a review comment of three sentences for the teammate: what goes wrong, why Lean refuses
   it, and how to avoid the trap next time. Put it in `chapters/03-statements-are-types/NOTES.md`
   (written by `./prove notes 03`) under a heading `## 03-review` that you add at its end. `NOTES.md` is yours; keep it out of commits to a public
   fork.

Done when: `./prove check 03-review` prints "goal met: pass". Then compare your comment with
`solutions/chapters/03-statements-are-types/review/REVIEW-ANSWER.md`.
