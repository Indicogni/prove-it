<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
This file is task text written by the course, not a fixture. `PR.md` and the teammate's file are the fixture.

# Review 23: the midpoint of the log index

A teammate opened a pull request with a specification for the midpoint helper of the log index's binary search, `spec`, and its proof for `midSafe`, `spec_ref`. Read `PR.md` for their description. Then review it the way lessons 12-01 and 23-02 taught: judge a statement by the wrong answers it lets through, and look for those wrong answers where overflow lives, at the top of the range.

The teammate's statement and proof sit in two GAP regions marked `-- @shipped`: they are the teammate's text, and the GAP markers say that you have not judged them yet.

1. Run the check:

   ```
   ./prove check 23-review
   ```

   As shipped, it reports the outcome the course expects for this file, "survives spec": the statement accepts a wrong version of `midSafe` that the course wrote. To see which one, delete the two `-- GAP` markers (only the markers, not the text) and run the check again. The report names the version by its author's one-line description.

   This step is a temporary workaround. Everywhere else in the course, deleting a GAP marker means "I have finished this region", and the grader holds you to it; here you delete them only to make the check name the wrong version, before you have judged anything. A later version of the grader will name it in the starter report, and this step will go.

2. Find the input that breaks it. In a scratch file at the repository root, `#eval (0xFFFF_FFFF_FFFF_FFFF + 0xFFFF_FFFF_FFFF_FFFF : UInt64) / 2` and compare the result with the pair it should lie between (lesson 23-02). Then read the hypotheses of `spec` for that pair: which one fails, and what does that mean for what `spec` says about the pair? Delete the scratch file when you are done.

3. Fix the statement inside region `s1`, keeping the shape `∀ p : UInt64 × UInt64, …` (the check decides your statement on one pair at a time). Then repair the proof inside region `g1` so that `spec_ref` goes through again. One hypothesis of the old proof is gone; find where the proof used it, and what bound on a `UInt64` word takes its place (lesson 23-01). The proof stays on the `.toNat` route, so it needs only the standard axioms. `/` is refused in your regions: the statement says where the midpoint must lie, not how to compute it. (A statement that recomputes the function, `mid p.1 p.2 = p.1 + (p.2 - p.1) / 2`, would pass a mutation check, because every wrong version differs from it, and it would carry over any bug of the formula it copies.)

4. Write a review comment of three sentences for the teammate: what the precondition excludes, why "offsets always fit" is not a reason to exclude it from the specification, and how to catch this next time. Put it in `chapters/23-bits/NOTES.md` (written by `./prove notes 23`) under "23-review".

Done when: `./prove check 23-review` prints "goal met: pass". Then compare your comment with `solutions/chapters/23-bits/review/REVIEW-ANSWER.md`.
