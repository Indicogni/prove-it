---
tier: review
minutes: 20
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
This file is task text written by the course, not a fixture. `PR.md` and the teammate's `CardFee.lean` are the fixture.

# Checkpoint 2 review: the small-payment fee

A teammate opened a pull request that defines business hours and proves a bound on the card fee. Read `PR.md` for their description. Then review it: run the tools before you read closely, and judge the statement by what it is about, not only by whether it builds.

The teammate's definition and proof sit in two GAP regions marked `-- @shipped`: they are the teammate's text, and the GAP markers say that you have not judged them yet. Under the pull request, the course added one theorem, `hours_examples`, which states what the ticket says about the hours. Its proof is a GAP for you.

1. Run the file and read every message Lean prints, warnings included. In the editor, open `CardFee.lean` and read the messages panel. In a terminal, check this part on its own:

   ```sh
   ./prove check checkpoints/CP2-after-12/review
   ```

2. Find the flaw, and decide what the pull request should have said.

3. Fix it inside the two `@shipped` regions, prove `hours_examples`, and delete every `-- GAP` marker. Leave the `-- @shipped` text on the region lines as it is: the check compares those lines with the course's.

4. Write a review comment of three sentences for the teammate: what was wrong, why the proof went through anyway, and how they could have caught it before opening the pull request. Keep it in your own notes; there is no file for it.

No hints for this part: the lessons are open, `HINTS.md` is not. The tactic policy is the CP2 policy: every tactic of chapters 00 to 12 on your path.

The check from step 1 grades the fix: no `sorry`, the standard axioms, `fee_small` and `hours_examples` unchanged, every hypothesis used, a hidden witness that applies `fee_small` to a concrete payment, and the CP2 tactic policy.

Done when: the checkpoint check (`./prove check --checkpoint 2`, or the one-part command of step 1) prints "goal met: pass" for `CardFee.lean`. Then compare your comment with `solutions/checkpoints/CP2-after-12/review/REVIEW-ANSWER.md`.
