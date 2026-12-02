<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
This file is task text written by the course, not a fixture. `PR.md` and the teammate's file are the fixture.

# Review 25: cached reads for the log store

A teammate opened a pull request that puts a read cache in front of the write log of lesson 25-01. Read `PR.md` for their description. Then review the change the way chapter 12 taught: a theorem is only as good as what it rests on, so let a tool tell you what each theorem depends on before you read the proofs closely.

The teammate's `put` and their proof of `put_cacheOk` sit in two GAP regions marked `-- @shipped`: they are the teammate's text, and the GAP markers say that you have not judged them yet.

1. Run the check and read the whole report, not only its last line:

   ```
   ./prove check 25-review
   ```

2. Ask what each theorem rests on, before you open any proof:

   ```
   ./prove axioms chapters/25-refinement/review/CachedStore.lean
   ```

   Which theorems have `sorryAx` in their list? The description calls `get_put` the result that puts everything together: what does it depend on?

3. Read the statement that is not proved as a sentence, with this `put` in mind. Is it true? Try one store whose cache holds a key, then write that key.

4. Fix the pull request inside the two regions: change `put` in region `s1` and prove `put_cacheOk` in region `g1`. Every theorem's statement is locked, and `view_put` must keep holding, so a `put` that stops writing the log does not pass. Delete both `-- GAP` markers when you are done.

5. Write a review comment of three sentences for the teammate: what the unproved theorem hides, what goes wrong for a user with the submitted `put`, and what you changed. Put it in `chapters/25-refinement/NOTES.md` (written by `./prove notes 25`) under "25-review".

Done when: `./prove check 25-review` prints "goal met: pass". Then compare your comment with `solutions/chapters/25-refinement/review/REVIEW-ANSWER.md`.
