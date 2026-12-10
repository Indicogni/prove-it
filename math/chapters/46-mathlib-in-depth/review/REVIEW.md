<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
This file is task text written by the course, not a fixture. `PR.md` and the teammate's lemma in `SurjectionApi.lean` are the fixture.

# Review 46: a lemma made more general

A teammate opened a pull request against a lemma of the course's math library: how big the kernel
of a surjective linear map is. Read `PR.md` for their description. Then review the change the way
lesson 46-02 describes a reviewer reading a pull request: let a tool find the problem before you
read closely.

1. Run the check and read the whole report, not only its last line:

   ```
   ./prove check 46-review
   ```

   Lean prints a warning and an error. For each one, say which line it points at and what it
   claims. The error is in the course check below the GAP region, which plays a caller elsewhere in
   the library.

2. Compare the statement before and after the pull request. Before it, the library said:

   ```lean
   theorem finrank_ker_of_surjective [FiniteDimensional K V] (f : V →ₗ[K] W)
       (hf : Function.Surjective f) :
       finrank K (LinearMap.ker f) = finrank K V - finrank K W
   ```

   Read both statements aloud, with the readings of lesson 46-01 (`finrank` is "the dimension of",
   `LinearMap.ker f` is "the kernel of `f`"). Which one does the caller need? For a surjective
   map, does the new statement give back the old one, or does a caller have to prove something
   more? What does the warning about `hf` say about how much of the hypothesis the new proof uses?

3. Fix it inside the GAP region. The region starts at the docstring, so you may change the
   statement: restore the one above, with its arguments in that order, over the division ring `K`
   and with no extra instance, and prove it. Keep the name, and write a docstring that says what
   the lemma states. Delete the `-- GAP` marker when you are done; the course check below the
   region stays as it is. Hidden checks apply your lemma to a concrete surjective map.

4. Write a review comment of three sentences for the teammate: what the pull request changed in
   the statement, which tool showed it, and what to do with the inequality if it is worth having.
   Put it in `math/chapters/46-mathlib-in-depth/NOTES.md` (written by `./prove notes 46`) under
   "46-review".

Hints: `HINTS.md`, under "46-review hint 1" to "hint 4".

File: `math/chapters/46-mathlib-in-depth/review/SurjectionApi.lean`

Done when: `./prove check 46-review` prints "goal met: pass". Then compare your comment with
`math/solutions/chapters/46-mathlib-in-depth/review/REVIEW-ANSWER.md`.
