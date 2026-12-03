---
tier: checkpoint
minutes: 10
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Checkpoint 2, transfer probes

Do these two first, before anything else in the checkpoint, and without running Lean. Each one is a prediction you made in an earlier lesson, asked again about a different piece of code. Write down your choice and how sure you are (50 %, 70 % or 90 %), then open `solutions/checkpoints/CP2-after-12/transfer/ANSWERS.md`.

Nothing here is recorded. The probes measure whether an idea moved with you from the lesson where you met it to a new place, which is the only kind of learning that helps on your own work. If you miss one, that is the most useful thing the checkpoint can tell you, and the answer file names the lesson to reread.

## Probe 1

A teammate wants to prove that halving a number and doubling it back gives the number:

```lean
example (n : Nat) : 2 * (n / 2) = n := by
  omega
```

`omega` fails. With one more hypothesis, `(h : n % 2 = 0)`, the same one-line proof succeeds. (`%` is read "mod": `n % 2` is the remainder of `n` on division by 2.) What did the hypothesis change?

- A. `omega` cannot handle `/` on natural numbers; with `h` it can avoid the division.
- B. Nothing about truth: the claim holds for every `n`, and `omega` needed a hint to find the proof.
- C. It ruled out the inputs where the claim is false: every odd `n`.
- D. It made the statement decidable, so `omega` could check it.

## Probe 2

Lean is asked to check this theorem:

```lean
theorem t : (3 : Nat) - 8 + 8 = 8 := by
  decide
```

What happens?

- A. It fails: `3 - 8` is negative, and a `Nat` cannot be negative.
- B. It builds, and the theorem holds.
- C. It fails: `decide` cannot evaluate a subtraction that goes below zero.
- D. It fails with an error at `3 - 8`: Lean refuses to subtract a larger number.
