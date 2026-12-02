---
id: CP3M-spec
tier: checkpoint
minutes: 55
lesson: 33-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

# Checkpoint CP3-M, blank page: the step of a sequence

## Requirement

A sequence of natural numbers is a function `a : ℕ → ℕ`: `a 0`, `a 1`, `a 2`, and so on. Some
sequences move in steps. The terms of `fun n => 4 * n + 6` are 6, 10, 14, 18, …: every one of them
is even, so they all lie on the multiples of 2. They also lie on the multiples of 1, but 2 is the larger of the
two; and no number larger than 2 divides every term.

Say that a natural number `d` is **the step** of a sequence `a` when two things hold: every term
`a n` is a multiple of `d`, and no number larger than `d` divides every term. Write this as the
definition `StepOf (a : ℕ → ℕ) (d : ℕ) : Prop` in region `s1`.

Then prove the thirteen theorems below it about your definition: the step of four sequences (two
of them start at 0, which every number divides), the step of every sequence in a family, three
numbers that are not the step of a sequence, a sequence that has no step at all, a family of
numbers that are not steps, and three consequences that hold for every sequence. If a theorem
refuses to be proved, read your definition again before you read the theorem again: the theorems
are fixed, and they were chosen so that each misreading of the prose the course tried fails at
least one of them.

Nobody grades the definition by reading it. A definition that says something else makes one of
the theorems false, and you will find out by failing to prove it.

## Required interface

| File | Namespace | Name | Statement or type | Yours |
|---|---|---|---|---|
| `Steps.lean` | `Steps` | `StepOf` | `(a : ℕ → ℕ) (d : ℕ) : Prop` | the body, `s1` |
| | | `cubic`, `evens`, `naturals`, `pairs`, `zeros`, `scaled` | `n ^ 3 + 2 * n`; `4 * n + 6`; `n`; `4 * (n / 2) + 6`; `0`; `scaled c n = c * (n + 1)` | nothing |
| | | `step_cubic`, `step_evens`, `step_naturals`, `step_pairs` | `StepOf cubic 3`, `StepOf evens 2`, `StepOf naturals 1`, `StepOf pairs 2` | g1 to g4 |
| | | `step_scaled` | `(c : ℕ) (hc : 0 < c) : StepOf (scaled c) c` | g5 |
| | | `not_step_cubic_one`, `not_step_cubic_six`, `not_step_evens_four` | `¬ StepOf cubic 1`, `¬ StepOf cubic 6`, `¬ StepOf evens 4` | g6 to g8 |
| | | `not_step_zeros` | `(d : ℕ) : ¬ StepOf zeros d` | g9 |
| | | `not_step_doubled` | `(c : ℕ) (hc : 0 < c) : ¬ StepOf (scaled (2 * c)) c` | g10 |
| | | `step_unique` | `(a : ℕ → ℕ) (d e : ℕ) (hd : StepOf a d) (he : StepOf a e) : d = e` | g11 |
| | | `step_of_first` | `(a : ℕ → ℕ) (d : ℕ) (h : ∀ n, d ∣ a n) (h0 : a 0 = d) (hd : 0 < d) : StepOf a d` | g12 |
| | | `step_dvd_add` | `(a : ℕ → ℕ) (d : ℕ) (h : StepOf a d) (m n : ℕ) : d ∣ a m + a n` | g13 |
| | | your lemmas | anything you need, in the `helpers` region | optional |

Readings: `∣` is "divides" (typed `\mid`, never the bar `|`), and `d ∣ x` means `x = d * k` for
some `k` (lesson 33-01); `^` is "to the power"; `n / 2` is division of natural numbers, which
rounds down (lesson 12-03); `ℕ` and `Nat` are the same type.

Vocabulary: inside `StepOf` you may write `∣`, `≤`, `<`, `=`, numerals, arithmetic, and the logic
of chapters 03 to 06 (`∀`, `∃`, `∧`, `∨`, `¬`, `→`). Library names such as `Nat.gcd` are refused
there: write the idea, not its library name. The grader also refuses the six sequences there.

Imports: `Mathlib.Tactic.IntervalCases`, already at the top of the file, and no other. It brings
`interval_cases`, `omega`, `decide` and `norm_num`, and the library facts about `∣`, `%` and `≤` on
natural numbers. For a claim about every `n`, the remainder route of lesson 33-04 works here: bound
the remainder, let Lean state how the remainder of a power depends on it, split with
`interval_cases`, and finish each case with `omega`. `ring` is not imported.

Tactic policy: the tactics introduced by chapter 33 on every path that includes CP3-M, so not
`grind` or `simpa`, which the Mathematics express path does not teach (a pass says "tactics within
the CP3-M policy"). You may name library lemmas you find: the search ladder of lesson 30-03 is part of
the task, and the lemmas about `∣` and `≤` that you need are on it. One limit of the checker: it
does not yet accept `^` in lines you type. The statements already contain every power you need;
when you need a fact about a power, let Lean state it, as in `have hp := Nat.pow_mod n 3 3` with
no type, and read it in the Infoview.

Witnesses: hidden theorems apply `step_scaled`, `not_step_doubled`, `step_unique`,
`step_of_first` and `step_dvd_add` to concrete sequences, so none of them is true only because its
hypotheses can never hold. You do not write them.

## What the grader checks

`./prove check --checkpoint 3M` grades this file with the rest of the checkpoint, and
`./prove check math/checkpoints/CP3M-after-33/spec` (or `./prove check CP3M-spec`) grades it
alone. A pass means the proofs were checked by the kernel against the locked statements, and in
detail:

- Every statement and every sequence is locked: only the GAP regions are yours.
- No `sorry` remains, and every proof uses only the standard axioms (`propext`,
  `Classical.choice`, `Quot.sound`).
- `StepOf` uses only the vocabulary above, and all thirteen theorems are proved about it.
- Every hypothesis of every theorem is used by your proof (advice, not a failure, if it is not).
- The tactic policy, and the constructs a gate refuses in your regions (`axiom`, `set_option`,
  `native_decide`, `macro` and the rest of AUTHORING §7.9).
- The hidden witnesses above.

How much to trust a local pass: the statement lock, the axiom list, the definition check and the
kernel replay are hard to fake. The tactic policy and the banned-construct check are honour-system
level for a learner who owns the files, because you can edit anything on your machine. Local runs
are not a sandbox: elaborating a Lean file runs code (lesson 12-05).

What a pass does not tell you: that your definition is the best one, or that it rejects readings
nobody tried. More than one way of writing the prose passes here, as long as it proves every
theorem; the theorems pin what the prose says, not the words you choose.

If the check fails, read which check and which theorem the report names; for most checks it also
names a lesson to revisit. Retake on the twin (`./prove check --checkpoint 3M --twin`) after at
least a day.

Done when: `./prove check --checkpoint 3M` prints "goal met: pass" for `Steps.lean`.
