---
id: 00-02-ex1
tier: warm-up
minutes: 5
lesson: 00-02
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# An input nobody tested

In lesson 00-02, a proof that `clamp lo hi x` is never above `hi` failed, and Lean's message listed two conditions on the inputs. Choose numbers for `lo`, `hi` and `x` that meet both conditions, so that `clamp` returns a value above `hi`. The lesson worked through one such input, lo = 10, hi = 5, x = 3; find a different one, for example one with x = 0. You write three values; there is no proof to write.

1. Read Lean's message again: on the lesson page, under "Reading the message", or with `./prove check chapters/00-the-claim-that-held/demos/ClampNoGuard.lean` once your workbench is set up.
2. Choose three numbers that fit both lines of the message. Write numbers from 0 up: negative numbers in your files come in a later lesson, so the check refuses `-1` here, although `Int` itself has negatives.
3. Try them before you commit to them. In the browser version of the file (the link on this exercise's card), add a line `#eval clamp 1 2 3` right above the last line, `end UntestedInput`, with your three numbers in place of 1, 2 and 3, in the order `lo`, `hi`, `x`. Lean shows the result beside it.
4. In the file, replace each `sorry` inside a GAP with your answer, and delete the `-- GAP` marker at the end of that line. Leave the lines that start with `-- >>>` and `-- <<<` as they are. `lo` comes first, then `hi`, then `x`.
5. Check your answer.

The hidden check evaluates `decide (hi < clamp lo hi x)`: it asks whether `clamp` returns a value above `hi` for your three numbers. A second check refuses the lesson's own input, 10, 5 and 3.

`./prove` needs the workbench from lesson 00-05. Until then, the browser version is the way in: fill in your numbers there and evaluate `decide (hi < clamp lo hi x)` yourself, on a line right above `end UntestedInput`.

The file is `chapters/00-the-claim-that-held/exercises/02-ex1-an-input-nobody-tested/UntestedInput.lean`.

Done when: `./prove check 00-02-ex1` prints "goal met: pass".
