<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
<!-- This file is task text written by the course, not a fixture. `PR.md` and the teammate's file are the fixture. -->

# Review 35: the sum law for three sequences

A teammate opened a pull request for the team's analysis notes: `tendsTo_add3`, the sum law for three sequences, built from a definition `Near` and two helpers, `near_add` and `all_near`. Read `PR.md` for their description. Then review the change the way you would review any proof: let a tool show you the problem before you read closely.

1. Run the check and read the whole report, not only its last line:

   ```
   ./prove check 35-review
   ```

   Lean names an argument, the type it has and the type it was expected to have. Put the two types side by side.

2. The two types can look as if they say the same thing. Unfold the definition that one of them mentions, in your head or with `unfold` in a scratch copy: what does each type promise about a distance, and what does `near_add` promise about the sum it returns? Where is the tolerance spent?

3. Fix it inside the GAP region: prove `tendsTo_add3`. The definition, both helpers and every statement stay as they are. Delete the `-- GAP` marker when you are done.

4. Write a review comment of three sentences for the teammate: what the pull request claims, which output showed that the claim was not proved, and what the design of `Near` hid. Put it in `math/chapters/35-limits/NOTES.md` (written by `./prove notes 35`) under "35-review".

In your own proof lines write `abs x` for the absolute value; Lean prints it back as `|x|`.

Done when: `./prove check 35-review` prints "goal met: pass". Then compare your comment with `math/solutions/chapters/35-limits/review/REVIEW-ANSWER.md`.
