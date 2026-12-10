<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
This file is task text written by the course, not a fixture. `PR.md` and the teammate's file are the fixture.

# Review 44: a faster `decide_prop`

A teammate opened a pull request that adds `decide_prop_fast`, a variant of lesson 44-04's `decide_prop`, and moves four theorems onto it. Read `PR.md` for their description. Then review it the way this chapter taught: a reflective proof has two parts, a checker that computes and a soundness theorem that turns its answer into a proof, and the question is always who ran the checker.

The file `DecidePropFast.lean` holds the reflection development of lesson 44-04 as the repository has it: `Formula`, `Formula.eval`, `Formula.evalB`, `assignments`, `Formula.taut`, `sound` and `reify`. Each part of the pull request sits in its own GAP region marked `-- @shipped`: the tactic in region `s1`, each theorem's proof in `g1` to `g4`. It is the teammate's text, and each `-- GAP` marker says that you have not judged that region yet. The statements sit outside the GAPs, so you cannot change them.

Elaborators run while Lean reads a file. Read the tactic before you run the check.

1. Run the check and read the whole report:

   ```
   ./prove check 44-review
   ```

   The report says the file is in its starter state, and names the outcome. Which theorems does it name, and what kind of name follows each one?

2. Ask for every declaration's axioms:

   ```
   ./prove axioms chapters/44-writing-tactics/review/DecidePropFast.lean
   ```

   Compare the line for `sound` with the line for `and_swap`. `and_swap` is proved by applying `sound`, so whatever `and_swap` rests on beyond `sound`'s axioms came from the other argument the tactic passed. Which line of the tactic produced that argument?

3. Say in your own words what the extra axiom asserts, and who checked it. What did the kernel check in `decide_prop`'s proof that it does not check here? Lesson 12-05 names the rung of the trust ladder this sits on; lesson 41-05 says what trusting it means.

4. Fix the pull request inside region `s1` of `chapters/44-writing-tactics/review/DecidePropFast.lean`. Keep the tactic's name and what it does with `reify`, `Formula.taut` and `sound`; change how the side condition `taut n f = true` is established, so that the kernel checks it. Then delete the `-- GAP` marker in every region you have judged, including the four proofs, which need no change.

5. Write a review comment of three sentences for the teammate: what the proofs now rest on and why that is not "the same thing", what the kernel checks after your fix, and what a pull request that wants speed should measure and say instead. Put it in `chapters/44-writing-tactics/NOTES.md` (written by `./prove notes 44`) under "44-review".

Done when: `./prove check 44-review` prints "goal met: pass". Then compare your comment with `solutions/chapters/44-writing-tactics/review/REVIEW-ANSWER.md`.
