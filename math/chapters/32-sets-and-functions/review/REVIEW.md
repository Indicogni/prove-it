<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
This file is task text written by the course, not a fixture. `PR.md` and the teammate's proof are the fixture.

# Review 32: renaming ids commutes with intersection

A teammate opened a pull request with one lemma for the team's set library: for a one-to-one map,
the image of an intersection is the intersection of the images. Read `PR.md` for their
description. Then review the change the way you would review any proof: let a tool find the
problem before you read closely.

1. Run the check and read the whole report, not only its last line:

   ```
   ./prove check 32-review
   ```

   Read every message Lean printed, the warning as well as the error. For each one, say which line
   it points at and what it claims.

2. Compare three things: the docstring above the theorem, the statement Lean checked, and the PR
   description. Read the statement aloud with the readings of lesson 32-03 (`''` is "the image
   under", `⊆` is "is a subset of"). Which direction of the equation does it state? Does that
   direction need `hf`? Lesson 32-03 proves one direction for every map, one-to-one or not.

3. Fix it inside the GAP region. The region starts at the theorem's header, so you may change the
   statement: make it say what the docstring promises, keep the name, the arguments and their
   order, and prove it. Keep the teammate's lines where they are right. Delete the `-- GAP` marker
   when you are done; the course check below the region stays as it is.

4. Write a review comment of three sentences for the teammate: what the lemma states and what it
   was meant to state, which message showed it, and how to catch this kind of gap next time. Put
   it in `math/chapters/32-sets-and-functions/NOTES.md` (written by `./prove notes 32`) under
   "32-review".

Done when: `./prove check 32-review` prints "goal met: pass". Then compare your comment with
`math/solutions/chapters/32-sets-and-functions/review/REVIEW-ANSWER.md`.
