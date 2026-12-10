<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
This file is task text written by the course, not a fixture. `PR.md` and the teammate's file are the fixture.

# Review 40: a length theorem for `reverse`

A teammate opened a pull request that adds `Vec.reverse` to the sensor service and proves it correct. Read `PR.md` for their description. Then review it the way this chapter taught: a vector already carries its length in its type (lesson 40-01), so ask what the theorem says that the type does not.

The teammate's theorem, header and proof, sits in one GAP region marked `-- @shipped`: it is the teammate's text, and the GAP marker says that you have not judged it yet. Below the region is a course check, not part of the pull request, that uses the theorem the way a caller would.

1. Run the check and read the whole report:

   ```
   ./prove check 40-review
   ```

   The teammate's theorem builds. The line that fails is the course check. Read the message: which pattern did `rw` look for, and what does the goal it searched hold instead?

2. Test the theorem on a function that does not reverse anything. In your editor, add these lines right above `end VecReverse`:

   ```lean
   def Vec.same {α : Type} {n : Nat} (xs : Vec α n) : Vec α n := xs

   example {α : Type} {n : Nat} (xs : Vec α n) :
       (Vec.same xs).toList.length = xs.toList.length := by
     rw [toList_length, toList_length]
   ```

   Does the teammate's proof go through for `same`? Which fact from lesson 40-01 does it use, and what does that fact say about every function from `Vec α n` to `Vec α n`? Delete the lines before you run the check again: the check refuses edits outside the GAP regions.

3. Fix the theorem inside the GAP region of `chapters/40-dependent-types/review/VecReverse.lean`. Keep the name and the arguments `{α : Type} {n : Nat} (xs : Vec α n)`, and state what `reverse` does to the readings, in a type where the two sides can be compared. Prove it, then delete the `-- GAP` marker. The course check then passes, and a hidden check applies your theorem to a batch of four. Hints 2 and 3 for 40-review give the statement and the lemma the step needs, if you want them.

4. Write a review comment of three sentences for the teammate: what the theorem proves, why the type had already proved it, and what to state instead. Put it in `chapters/40-dependent-types/NOTES.md` (written by `./prove notes 40`) under "40-review".

Done when: `./prove check 40-review` prints "goal met: pass". Then compare your comment with `solutions/chapters/40-dependent-types/review/REVIEW-ANSWER.md`.
