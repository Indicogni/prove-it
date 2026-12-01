---
id: CP1-spec-twin
tier: checkpoint
minutes: 50
lesson: 07-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

# Checkpoint 1 twin, blank page: bounded sequences

> **Not gradable yet.** As for the primary item, the grader cannot check this twin in place yet
> (`./prove check --checkpoint 1 --twin` prints "not implemented yet"). "How to check today" in
> `../../README.md` says what works.

Take this twin at least a day after a failed attempt at `../README.md`, or as a second pass. It
asks for the same skills over sequences of natural numbers.

## Requirement

A sequence of natural numbers is a function `u : Nat → Nat`: `u n` is its term number `n`.
`Sequences.lean` fixes one sequence, `a n = 4 * n + 6` (6, 10, 14, …), and one word:
`Bounds b x` says that the number `b` bounds `x` from above, that is, `x ≤ b`.

**Part A: prove or refute.** Four claims, each with its negation:

1. One term of `a` exceeds every number.
2. For any sequence `u`, the terms `u (0 + n)` and `u (n + 0)` are equal.
3. Every number is exceeded by some term of `a`.
4. No term of `a` is a multiple of 7, unless it is a multiple of 49.

Each pair holds one true statement and one false one. For each pair, prove the true one and
leave the other as shipped, with its GAP marker. The pairs are not in the order of the primary
item, and the position of the true statement in a pair tells you nothing. Read each claim as a
game: who picks first, and what must the other side answer?

**Part B: a definition from prose.** Call a sequence **bounded** when one number bounds all of
its terms. Write this as the definition `Bounded (u : Nat → Nat) : Prop` in region `s1`, using
`Bounds`. Then prove the nine theorems below it: two sequences that are bounded, a family of
them, three that are not, a family of those, and two consequences. The theorems are fixed; if one
refuses to be proved, read your definition again first.

The statements and the sequences are supplied. The proof bodies and the body of `Bounded` are
yours, with no skeleton.

## Required interface

| File | Namespace | Name | Statement | Yours |
|---|---|---|---|---|
| `Sequences.lean` | `Sequences` | `a`, `Bounds` | as supplied | nothing |
| | | `one_exceeds_all` / `_neg` | `∃ n : Nat, ∀ m : Nat, m < a n`, and its `¬` | one of g1, g2 |
| | | `zero_shift` / `_neg` | `∀ (u : Nat → Nat) (n : Nat), u (0 + n) = u (n + 0)`, and its `¬` | one of g3, g4 |
| | | `exceeds_each` / `_neg` | `∀ m : Nat, ∃ n : Nat, m < a n`, and its `¬` | one of g5, g6 |
| | | `seven_or_49` / `_neg` | `∀ n : Nat, ¬ 7 ∣ a n ∨ 49 ∣ a n`, and its `¬` | one of g7, g8 |
| | | `Bounded` | `(u : Nat → Nat) : Prop` | the body, s1 |
| | | `seven`, `residue`, `constant`, `shiftOne`, `odds`, `shifted` | the sequences of Part B, as supplied | nothing |
| | | `bounded_seven`, `bounded_residue` | `Bounded seven`, `Bounded residue` | g9, g10 |
| | | `bounded_constant` | `∀ c : Nat, Bounded (constant c)` | g11 |
| | | `not_bounded_a`, `not_bounded_shiftOne`, `not_bounded_odds` | `¬ Bounded …` | g12 to g14 |
| | | `not_bounded_shifted` | `∀ c : Nat, ¬ Bounded (shifted c)` | g15 |
| | | `bounded_first_three` | `(u : Nat → Nat) (h : Bounded u) : ∃ b : Nat, Bounds b (u 0) ∧ Bounds b (u 1) ∧ Bounds b (u 2)` | g16 |
| | | `not_bounded_of_exceeds` | `(u : Nat → Nat) (h : ∀ m : Nat, ∃ n : Nat, m < u n) : ¬ Bounded u` | g17 |

Axioms, witness and tactic policy are those of the primary item (`../README.md`): the
constructive list for every statement (and the same trap: split an `∧` before `omega`); the
hidden `first_three_witness` applies `bounded_first_three` to `seven`, and `exceeds_witness`
applies `not_bounded_of_exceeds` to `a`; what the course has introduced by lesson 07-05 on every path;
witnesses written as variables, numerals or functions of the file; `Bounds` and the logical
symbols inside `Bounded`, never the sequences of Part B.

## What the grader checks

Once the checkpoint check lands, `./prove check --checkpoint 1 --twin` grades this file, and
`./prove check checkpoints/CP1-after-07/spec/twin` grades it alone. The checks and how far to trust a local pass are those of the primary item: the
statement lock, one proved slot per pair, no `sorry` outside the unchosen slots, the
constructive axiom list, the vocabulary of `Bounded`, all nine Part B theorems, the tactic
policy of lesson 07-05, the constructs a gate refuses, and hidden checks that use your theorems.
The statement lock, the axiom list and the kernel replay are hard to fake; the tactic policy is
honour-system level on your own machine.

Done when: `./prove check --checkpoint 1 --twin` prints "goal met: pass". That command does not
grade yet; see the notice at the top.
