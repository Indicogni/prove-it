---
id: CP3M-transfer
tier: checkpoint
minutes: 10
lesson: 31-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Checkpoint CP3-M, transfer probes

Do these two first, before anything else in the checkpoint, and without running Lean. Each one is a prediction you made in an earlier lesson, asked again about a different piece of code. Write down your choice and how sure you are (50 %, 70 % or 90 %), then open `math/solutions/checkpoints/CP3M-after-33/transfer/ANSWERS.md`.

Nothing here is recorded. The probes measure whether an idea moved with you from the lesson where you met it to a new place, which is the only kind of learning that helps on your own work. If you miss one, that is the most useful thing the checkpoint can tell you, and the answer file names the lesson to reread.

## Probe 1

`x` and `y` are real numbers, and the context holds `hy : y ≠ 0` (`≠` is read "is not equal to"). The goal is

```lean
x / y * y = x
```

What does `ring` do with it?

- A. It closes the goal: dividing by `y` and multiplying by `y` cancel, and `hy` says that `y` is not 0.
- B. It does not close the goal: `ring` reads no hypothesis, and without `hy` the equation is false at `y = 0`.
- C. It closes the goal: in a field, `x / y * y = x` holds for every `y`, so `ring` does not even need `hy`.
- D. It stops with an error: `ring` refuses any goal that divides by an unknown.

## Probe 2

A file imports Mathlib. The goal is `3 ∣ 12` about natural numbers (`∣` is read "divides"), and you write one line:

```lean
example : 3 ∣ 12 := by
  use 4
```

What does Lean show after `use 4`?

- A. The goal `12 = 3 * 4`, still to prove.
- B. No goals: `use 4` filled in the witness and closed what was left.
- C. An error: `use` gives a witness to an `∃` goal, and `3 ∣ 12` is not one.
- D. The goal `3 * 4 = 12`, still to prove.
