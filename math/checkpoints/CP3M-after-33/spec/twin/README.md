---
id: CP3M-spec-twin
tier: checkpoint
minutes: 55
lesson: 33-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

# Checkpoint CP3-M, blank page (twin): the batch size of an order stream

## Requirement

A warehouse ships one product in batches of a fixed size. A stream of orders is a function
`q : ℕ → ℕ`: on day `n`, customers order `q n` units. The stream `fun n => 10 * n + 4` orders 4,
14, 24, 34, … units: every order is a whole number of batches of 2. Batches of 1 also pack every
order, but 1 is a smaller batch than 2; and no batch size larger than 2 packs every order exactly.

Say that a natural number `b` is **the batch size** of a stream `q` when two things hold: every
order `q n` is a whole number of batches of `b` (that is, a multiple of `b`), and no batch size
larger than `b` packs every order exactly. Write this as the definition
`BatchSize (q : ℕ → ℕ) (b : ℕ) : Prop` in region `s1`.

Then prove the thirteen theorems below it about your definition: the batch size of four streams
(two of them order nothing on day 0, and every batch size packs an empty order), the batch size of
every stream in a family, three numbers that are not the batch size of a stream, a stream that has
no batch size at all, a family of numbers that are not batch sizes, and three consequences that
hold for every stream. If a theorem refuses to be proved, read your definition again before you
read the theorem again: the theorems are fixed, and they were chosen so that each misreading of the
prose the course tried fails at least one of them.

Nobody grades the definition by reading it. A definition that says something else makes one of
the theorems false, and you will find out by failing to prove it.

## Required interface

| File | Namespace | Name | Statement or type | Yours |
|---|---|---|---|---|
| `Batches.lean` | `Batches` | `BatchSize` | `(q : ℕ → ℕ) (b : ℕ) : Prop` | the body, `s1` |
| | | `cubeOrders`, `steady`, `counted`, `twoDay`, `idle`, `crates` | `n ^ 3 + 5 * n`; `10 * n + 4`; `3 * n`; `4 * (n / 2) + 8`; `0`; `crates k n = k * (2 * n + 1)` | nothing |
| | | `batch_cubeOrders`, `batch_steady`, `batch_counted`, `batch_twoDay` | `BatchSize cubeOrders 6`, `BatchSize steady 2`, `BatchSize counted 3`, `BatchSize twoDay 4` | g1 to g4 |
| | | `batch_crates` | `(k : ℕ) (hk : 0 < k) : BatchSize (crates k) k` | g5 |
| | | `not_batch_cubeOrders_three`, `not_batch_cubeOrders_twelve`, `not_batch_steady_four` | `¬ BatchSize cubeOrders 3`, `¬ BatchSize cubeOrders 12`, `¬ BatchSize steady 4` | g6 to g8 |
| | | `not_batch_idle` | `(b : ℕ) : ¬ BatchSize idle b` | g9 |
| | | `not_batch_tripled` | `(k : ℕ) (hk : 0 < k) : ¬ BatchSize (crates (3 * k)) k` | g10 |
| | | `batch_unique` | `(q : ℕ → ℕ) (b c : ℕ) (hb : BatchSize q b) (hc : BatchSize q c) : b = c` | g11 |
| | | `batch_of_first` | `(q : ℕ → ℕ) (b : ℕ) (h : ∀ n, b ∣ q n) (h0 : q 0 = b) (hb : 0 < b) : BatchSize q b` | g12 |
| | | `batch_dvd_add` | `(q : ℕ → ℕ) (b : ℕ) (h : BatchSize q b) (m n : ℕ) : b ∣ q m + q n` | g13 |
| | | your lemmas | anything you need, in the `helpers` region | optional |

Readings: `∣` is "divides" (typed `\mid`, never the bar `|`), and `d ∣ x` means `x = d * k` for
some `k` (lesson 33-01); `^` is "to the power"; `n / 2` is division of natural numbers, which
rounds down (lesson 12-03); `ℕ` and `Nat` are the same type.

Vocabulary: inside `BatchSize` you may write `∣`, `≤`, `<`, `=`, numerals, arithmetic, and the logic
of chapters 03 to 06 (`∀`, `∃`, `∧`, `∨`, `¬`, `→`). Library names such as `Nat.gcd` are refused
there: write the idea, not its library name. The grader also refuses the six streams there.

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
when you need a fact about a power, let Lean state it, as in `have hp := Nat.pow_mod n 3 6` with
no type, and read it in the Infoview.

Witnesses: hidden theorems apply `batch_crates`, `not_batch_tripled`, `batch_unique`,
`batch_of_first` and `batch_dvd_add` to concrete streams, so none of them is true only because its
hypotheses can never hold. You do not write them.

## What the grader checks

`./prove check --checkpoint 3M --twin` grades this file with the rest of the checkpoint, in place of `spec/`, and
`./prove check math/checkpoints/CP3M-after-33/spec/twin` (or `./prove check CP3M-spec-twin`) grades it
alone. A pass means the proofs were checked by the kernel against the locked statements, and in
detail:

- Every statement and every stream is locked: only the GAP regions are yours.
- No `sorry` remains, and every proof uses only the standard axioms (`propext`,
  `Classical.choice`, `Quot.sound`).
- `BatchSize` uses only the vocabulary above, and all thirteen theorems are proved about it.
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
names a lesson to revisit. If you took this twin as a retake, revisit the lessons the report names first.

Done when: `./prove check --checkpoint 3M --twin` prints "goal met: pass" for `Batches.lean`.
