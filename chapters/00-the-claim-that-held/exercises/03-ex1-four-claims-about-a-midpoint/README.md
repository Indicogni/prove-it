---
id: 00-03-ex1
tier: core
minutes: 8
lesson: 00-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Four claims about a midpoint

`midpoint lo hi` is the number halfway between `lo` and `hi`, rounded down (the floor) to an integer. Here are four claims about it, in the same order as in the file:

1. If `lo` is at most `hi`, the midpoint is at least `lo`.
2. If `lo` is at most `hi`, the midpoint is at most `hi`.
3. If `lo` is below `hi`, the midpoint is below `hi`.
4. If `lo` is below `hi`, the midpoint is above `lo`.

One of them is false for some input. Your answer is three values: the number of that claim, and an input `lo`, `hi` where it fails. You write no proof.

1. Predict from intuition: which claim fails? Write your prediction and how sure you are in your notes (a text file of your own until lesson 00-05) before you look at anything else.
2. Step through Lean's four proof attempts: on the lesson page, in "Lean's four attempts", or, once your workbench is set up (lesson 00-05), with `./prove goals chapters/00-the-claim-that-held/demos/MidpointClaims.lean`. To read the message of the attempt that fails, run `./prove check chapters/00-the-claim-that-held/demos/MidpointClaims.lean`.
3. Turn the failing attempt's message into an input: two numbers from 0 up that make the claim's "if" part true and its conclusion false. Write numbers from 0 up: negative numbers in your files come in a later lesson, so the check refuses `-1` here, although `Int` itself has negatives.
4. Try your numbers in the browser version: add `#eval holdsAt k lo hi` with your claim number and numbers in place of `k`, `lo` and `hi` (the comment in the file says where). `false` means the claim fails at that input.
5. In the file, replace each `sorry` inside a GAP with your answer, and delete the `-- GAP` marker at the end of that line. Leave the lines that start with `-- >>>` and `-- <<<` as they are. Then check.

What the hidden check evaluates: `holdsAt failingClaim lo hi`, the claim you named at the input you gave, and it passes when the answer is `false`. If the "if" part of a claim is false at your input, the claim makes no promise there, so it counts as holding (lesson 00-03, the row for `→`): pick an input where the "if" part is true.

The `./prove` commands need the workbench from lesson 00-05. Until then, the browser version linked on the exercise card is the way in.

Repo path: `chapters/00-the-claim-that-held/exercises/03-ex1-four-claims-about-a-midpoint/MidpointCheck.lean`

Done when: `./prove check 00-03-ex1` prints "goal met: pass".
