<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
This file is task text written by the course, not a fixture. `PR.md` and the teammate's code in `Refund.lean` are the fixture.

# Review 01: a refund that cannot go below zero

A teammate changed the type of one function, `refund`, which computes what the shop pays back when an order is cancelled. Read `PR.md` for their description, and the header of `Refund.lean` for what a refund means to the business. Then review the change the way you would review any code: let a tool find the problem before you read closely.

1. Run the check and read the whole report, not only its last line:

   ```
   ./prove check 01-review
   ```

2. The report names a line Lean refuses. It is not inside the teammate's change: it is one of the team's tests below it. Which test is it, and what value does it expect? Lesson 01-02 showed the same message for `(-3 : Nat)`, a value written with a type it cannot have. Which value on this line has no place in the type `refund` now returns?

3. Now see what the shipped code computes for that test's inputs. In your editor, add this line right above `end Refund` and read the answer in the Infoview:

   ```lean
   #eval refund 30 50
   ```

   Compare it with the header of the file: what should a refund be when the fee is bigger than the payment, and who loses money if it is the value you see? Delete the line before you run the check again: the check refuses edits outside the GAP regions.

4. Fix the change inside GAP `g1` so that `refund` meets the billing rule in the header of `Refund.lean`: when the fee is bigger than the payment, it returns the negative difference, which billing collects. Lesson 01-02, "Where the subtraction happens", shows where a subtraction must happen for that. Leave the team's tests as they are: they describe what the business needs, and the check refuses any edit to them. Delete the `-- GAP` marker when you are done.

5. Write a review comment of three sentences for the teammate: what goes wrong, why Lean behaves that way, and how to avoid the trap next time. Put it in `chapters/01-values-types-functions/NOTES.md` (written by `./prove notes 01`) under "01-review".

The hidden checks evaluate `refund` at three more pairs of amounts, one of them with the fee above the payment, and compare each answer with the business rule in the header.

Done when: `./prove check 01-review` prints "goal met: pass". Then compare your comment with `solutions/chapters/01-values-types-functions/review/REVIEW-ANSWER.md`.
