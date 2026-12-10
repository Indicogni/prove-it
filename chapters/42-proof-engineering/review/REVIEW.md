<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
This file is task text written by the course, not a fixture. `PR.md` and the teammate's file are the fixture.

# Review 42: one tag on the quota library

A teammate opened a pull request that adds one attribute to the quota library. Read `PR.md` for their description. Then review it the way lesson 42-02 taught: the set of lemmas tagged `@[simp]` is part of a library's interface, and a lemma can be true and still be the wrong lemma to tag.

The file `QuotaSimpSet.lean` holds the library and three client theorems that the team already relies on. The pull request's changed lemma sits in one GAP region marked `-- @shipped`: it is the teammate's text, and the GAP marker says that you have not judged it yet. The client theorems sit outside the GAPs, so you cannot edit them; your fix has to be in the library.

1. Run the check and read the whole report:

   ```
   ./prove check 42-review
   ```

   Two of the three client theorems stop with unsolved goals. Read the goal that `simp` left in each: which function is applied to what, and which `@[simp]` lemma of the library would have rewritten that term if the term had kept its old shape?

2. Ask `simp` itself. In your editor, add these lines right above `end QuotaSimpSet`:

   ```lean
   example (q : Quota) (a b : Nat) :
       ((q.charge a).charge b).remaining = q.remaining - (a + b) := by
     simp?
   ```

   Which lemmas does the suggestion list, and which lemma of the library is missing from it? Lesson 42-02 says in which order `simp` visits the parts of a term: use it to say why that lemma never fired. Delete the lines before you run the check again: the check refuses edits outside the GAP regions.

3. Fix the library inside the GAP region of `chapters/42-proof-engineering/review/QuotaSimpSet.lean`. Keep `charge_def`, with its name and its statement: other code may cite it by name. Then delete the `-- GAP` marker. The three client theorems then pass, and a hidden check applies the second one to a concrete quota.

4. Write a review comment of three sentences for the teammate: what the tag does to every goal that mentions `charge`, which client theorems it breaks and why, and what to do instead when someone wants `simp` to see inside `charge`. Put it in `chapters/42-proof-engineering/NOTES.md` (written by `./prove notes 42`) under "42-review".

Done when: `./prove check 42-review` prints "goal met: pass". Then compare your comment with `solutions/chapters/42-proof-engineering/review/REVIEW-ANSWER.md`.
