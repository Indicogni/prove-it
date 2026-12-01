<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
This file is task text written by the course, not a fixture. `PR.md` and the teammate's `CardFee.lean` are the fixture.

# Checkpoint 2 review: the small-payment fee

A teammate opened a pull request that defines business hours and proves a bound on the card fee. Read `PR.md` for their description. Then review it: run the tools before you read closely, and judge the statement by what it is about, not only by whether it builds.

The teammate's definition and proof sit in two GAP regions marked `-- @shipped`: they are the teammate's text, and the GAP markers say that you have not judged them yet. Under the pull request, the course added one theorem, `hours_examples`, which states what the ticket says about the hours. Its proof is a GAP for you.

1. Run the file and read every message Lean prints, warnings included. In the editor, open `CardFee.lean` and read the messages panel. In a terminal, `./prove check` refuses a file inside a checkpoint item folder until the checkpoint check lands, so work in `CardFee.lean` and check a copy in your own folder (`./prove my-proofs init` makes it once), copying again after every edit:

   ```sh
   cp checkpoints/CP2-after-12/review/CardFee.lean my-proofs/
   ./prove check my-proofs/CardFee.lean
   ```

2. Find the flaw, and decide what the pull request should have said.

3. Fix it inside the two `@shipped` regions, prove `hours_examples`, and delete every `-- GAP` marker. Leave the `-- @shipped` text on the region lines as it is: the check compares those lines with the course's.

4. Write a review comment of three sentences for the teammate: what was wrong, why the proof went through anyway, and how they could have caught it before opening the pull request. Keep it in your own notes; there is no file for it.

No hints for this part: the lessons are open, `HINTS.md` is not. Until the checkpoint's own tactic policy lands, the course grades this file at lesson 12-06 on the Essentials list, which refuses `split`, `grind`, `simpa` and `fun_induction` even if your path taught them; a refusal of one of those four is the course's limit, not a mistake of yours.

**Checking your work today.** The fix cannot be graded yet. The copy's "goal met" from step 1 says only that it has no `sorry` and uses the standard axioms. It does not check that `fee_small` and `hours_examples` are unchanged, nor run the hidden witness, so it is not a pass.

Done when: the checkpoint check (`./prove check --checkpoint 2`, once it lands) prints "goal met: pass" for `CardFee.lean`. Then compare your comment with `solutions/checkpoints/CP2-after-12/review/REVIEW-ANSWER.md`.
