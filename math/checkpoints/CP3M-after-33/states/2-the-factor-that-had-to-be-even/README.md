---
id: CP3M-st2
tier: read-state
minutes: 12
lesson: 33-01
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# States task 2: the factor that had to be even

The claim: for every natural number `n`, the product `n * (n + 1)` is even, that is, `2 ∣ n * (n + 1)` (`∣` is read "divides" and typed `\mid`). Of two numbers next to each other, one is even, so the product is even. A teammate started a proof, stopped at a `sorry`, and now wonders whether the claim is false.

Read the attempt, `attempt/EvenAttempt.lean`, one step at a time:

```sh
./prove goals math/checkpoints/CP3M-after-33/states/2-the-factor-that-had-to-be-even/attempt/EvenAttempt.lean
```

Add `:` and a line number to the path to see the state before and after that line, or put the cursor at the end of each tactic line in the editor. At each step, ask: is the goal still true for every `n`? Try small values of `n` on paper before you trust a step.

1. In `ANSWERS.toml`, next to this README, answer the three questions it asks:
   - `unprovable_at`: the line number of the tactic after which the goal was no longer true for every `n` (digits only).
   - `smallest_n`: the smallest `n` for which the goal left by that line is false (digits only).
   - `move`: was that line's move SAFE or a CHOICE, in the sense of lesson 05-02? Write `safe` or `choice`, in lower case.
2. Prove `two_dvd_mul_succ` in `EvenFix.lean`. The statement is locked; the moves are yours. This proof may not name a library lemma: the claim itself is in the library under several names, and citing one would skip the point. The refusal covers every library name, those the lessons taught included, such as `dvd_mul_of_dvd_left` from lesson 30-02: for those, the grader's message that the name "is not introduced in the course yet" means only that this task refuses it. Build the witness of each `∣` yourself, as in lesson 33-01, after deciding which factor is even. `omega` turns a remainder fact such as `n % 2 = 0` into `2 ∣ n`, and `ring` checks the equation of a witness. To rewrite with an equation, state it first with `have e : … := by ring` and then `rw [e]`: the term form `show … by ring` inside `rw` is not accepted yet, and the grader names it `by ring`. The tactic policy is the CP3-M policy: the tactics introduced by chapter 33 on every path that includes CP3-M (so not `grind` or `simpa`).

No hints for this part: the lessons are open, `HINTS.md` is not.

**Checking your work.** Check this task on its own with `./prove check math/checkpoints/CP3M-after-33/states/2-the-factor-that-had-to-be-even` (or `./prove check CP3M-st2`). It grades `EvenFix.lean` (no `sorry`, the standard axioms, the statement unchanged, no library lemma named, and the CP3-M tactic policy) and compares `ANSWERS.toml` with the protected answers. After a pass, `math/solutions/checkpoints/CP3M-after-33/states/2-the-factor-that-had-to-be-even/EXPLAIN.md` explains each answer and names the lessons to revisit.

Done when: the checkpoint check (`./prove check --checkpoint 3M`, or the one-task command above) prints "goal met" for this task's two files, `EvenFix.lean` and `ANSWERS.toml`.
