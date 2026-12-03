---
tier: review
minutes: 20
lesson: 12-02
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
This file is task text written by the course, not a fixture. `PR.md` and the teammate's `Shortfall.lean` are the fixture.

# Checkpoint CP3-M review: the shortfall bound

A teammate opened a pull request that defines when a withdrawal overdraws an account and proves a bound on the shortfall. Read `PR.md` for their description. Then review it: run the tools before you read closely, and judge the statement by what it is about, not only by whether it builds.

The teammate's definition and proof sit in two GAP regions marked `-- @shipped`: they are the teammate's text, and the GAP markers say that you have not judged them yet. Under the pull request, the course added one theorem, `overdrawn_examples`, which states what the ticket says about overdrawing. Its proof is a GAP for you.

1. Run the file and read every message Lean prints, warnings included. In the editor, open `Shortfall.lean` and read the messages panel. In a terminal, check this part on its own:

   ```sh
   ./prove check math/checkpoints/CP3M-after-33/review
   ```

2. Find the flaw, and decide what the pull request should have said.

3. Fix it inside the two `@shipped` regions, prove `overdrawn_examples`, and delete every `-- GAP` marker. Leave the `-- @shipped` text on the region lines as it is: the check compares those lines with the course's.

4. Write a review comment of three sentences for the teammate: what was wrong, why the proof went through anyway, and how they could have caught it before opening the pull request. Keep it in your own notes; there is no file for it.

No hints for this part: the lessons are open, `HINTS.md` is not. The tactic policy is the CP3-M policy: the tactics introduced by chapter 33 on every path that includes CP3-M (so `simpa`, from lesson 30-05, but not `grind`).

The check of the first step grades the fix: no `sorry`, the standard axioms, `shortfall_bounds` and `overdrawn_examples` unchanged, every hypothesis used, a hidden witness that applies `shortfall_bounds` to a concrete withdrawal, and the CP3-M tactic policy. Inside `Overdrawn` you may write comparisons, arithmetic, and the casts to `ℤ` of lesson 31-02.

Done when: the checkpoint check (`./prove check --checkpoint 3M`, or the one-part command above) prints "goal met: pass" for `Shortfall.lean`. Then compare your comment with `math/solutions/checkpoints/CP3M-after-33/review/REVIEW-ANSWER.md`.
