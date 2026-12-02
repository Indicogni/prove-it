<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
This file is task text written by the course, not a fixture. `PR.md` and the teammate's proof are the fixture.

# Review 30: a bound on the squared margin

A teammate opened a pull request with one theorem for the survey notes, `margin_sq_le`: for two
counts `m` and `n`, the square of their margin, as a real number, is at most `m ^ 2 + n ^ 2`. Read
`PR.md` for their description. The course added one line below their theorem, a course check
that uses the lemma the way the notes do, for a survey with 2 yes-votes and 5 no-votes. Review the
change the way you would review any proof: let the tools find the problem before you read
closely.

1. Run the check and read the whole report, not only its last line:

   ```
   ./prove check 30-review
   ```

   Which line fails? Lean prints two types: what the lemma proves at 2 and 5, and what the notes
   need. Where does the cast arrow `↑` sit in each? Lesson 30-05 reads messages of this kind.

2. Now read the teammate's statement, the line that starts `theorem margin_sq_le`. In which type
   is `m - n` computed, and where is the result cast to `ℝ`? Compute `2 - 5` in that type. What
   does the theorem say when `m < n`, and is that the margin the PR describes?

3. Fix the pull request inside the GAP region: state the theorem the PR describes, with the
   subtraction done in `ℝ`, and prove it. The theorem's name and its explicit arguments stay as
   they are, and the course check below the region must elaborate unchanged. The proof has four
   moves. Multiply the square out: (m − n)² becomes m² − 2mn + n². Move the middle term to the
   end: m² + n² − 2mn. Now the left side is the right side minus something, and taking away
   something nonnegative does not make a number larger. That something, 2mn, is at least zero
   because each cast of a natural number is: the notes already prove it as
   `two_mul_counts_nonneg`, above the region.
   The first two moves are one `rw [...]` with two lemmas, the last is one `exact`; find the
   three lemma names with the ladder of lesson 30-03. The checker does not yet accept `^` in a
   term you write inside a proof, so do not restate the goal with `have`; rewrite it. Delete the
   `-- GAP` marker when you are done.

4. Write a review comment of three sentences for the teammate: what the green build hid, which
   tool showed it, and what to check before calling a statement finished. `./prove notes 30`
   writes `math/chapters/30-meeting-mathlib/NOTES.md` with one section per lesson and no section
   for this item: add a heading `## 30-review` at the end of the file yourself, and put the
   comment under it.

Done when: `./prove check 30-review` prints "goal met: pass". Then compare your comment with
`math/solutions/chapters/30-meeting-mathlib/review/REVIEW-ANSWER.md`.
