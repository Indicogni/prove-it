<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
This file is task text written by the course, not a fixture. `PR.md` and the teammate's file are the fixture.

# Review 41: equal or different, for minute buckets

A teammate opened a pull request that adds one theorem to the minute-bucket library, the quotient of timestamps by "same minute" from lesson 41-00 (on the math paths, the same construction is lesson 32-05's). Read `PR.md` for their description. The library has a contract, written in its `check.toml`: every proof in it stays within `propext` and `Quot.sound`. The team keeps the library choice-free so that each of its theorems says how to compute what it claims (lesson 41-03). Review the pull request against that contract.

The teammate's proof sits in one GAP region marked `-- @shipped`: it is the teammate's text, and the GAP marker says that you have not judged it yet. The statement above the region is locked.

1. Run the check and read the whole report before you read the proof closely:

   ```
   ./prove check 41-review
   ```

   The file builds. Which axiom does the report name, and is it inside the library's contract? Then run `./prove axioms chapters/41-under-the-hood/review/MinuteBuckets.lean` and read the line for `bucket_eq_or_ne`.

2. Find the line that brings the axiom in. `by_cases h : p` needs a way to decide `p` (lesson 41-04). Which `p` does the teammate split on, what type do `x` and `y` have, and where would a procedure that decides `x = y` for two buckets come from? Compare with a split on `a / 60 = b / 60` for two timestamps `a` and `b`.

3. Fix the proof inside the GAP region of `chapters/41-under-the-hood/review/MinuteBuckets.lean`, keeping the statement. Work on timestamps, where the question is decidable: take each bucket apart into a timestamp (`induction x using Quotient.ind with`, lesson 41-00 or 32-05), split on the equation between the two minutes, and turn each side back into a statement about buckets with `Quotient.sound` and `Quotient.exact`. When you are done, delete the trailing `-- GAP` comment at the end of the teammate's last line; keep the `-- >>> GAP g1` and `-- <<< GAP g1` lines, which mark the region the grader reads.

4. Write a review comment of three sentences for the teammate: what the proof assumes that the contract does not allow, why `by_cases` on buckets needs it, and what to split on instead. Put it in `chapters/41-under-the-hood/NOTES.md` (written by `./prove notes 41`) under "41-review".

Done when: `./prove check 41-review` prints "goal met: pass". Then compare your comment with `solutions/chapters/41-under-the-hood/review/REVIEW-ANSWER.md`.
