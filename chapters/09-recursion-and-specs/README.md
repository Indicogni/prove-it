---
chapter: 09
title: Recursion, termination and specifications
part: III
branch: spine
package: core
skills: [intent, abstraction, evidence]
gate: true
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 09 · Recursion, termination and specifications

Halve an even number, send an odd number `n` to `3 * n + 1`, and count the steps until you reach `1`. Here `%` is the remainder (`n % 2 = 0` means `n` is even) and `/` divides and rounds down. As a recursive function:

```lean
def collatz (n : Nat) : Nat :=
  if n ≤ 1 then 0
  else if n % 2 = 0 then 1 + collatz (n / 2)
  else 1 + collatz (3 * n + 1)
```

Lean refuses it:

{{output 09-recursion-and-specs/demos/CollatzRefused}}

Lean tried the obvious measure, `n` itself, and the last line is the goal it could not prove. That goal is false for every odd `n` above 1. Is there some other measure that shrinks? That is the same question as whether every walk reaches `1`: every start anyone has checked does, and nobody has proved that all do. Lesson 09-03 covers recursions whose measure you can name, 09-04 those where nobody can.

The chapter also separates what a function should do, its **specification**, from how it does it, its **implementation**, and proves that they agree. It ends with a sort whose output is proved in order, running as a program you build; the permutation half follows in 10-05.

## Before you start

**Assumed knowledge:** chapter 08 (induction on numbers and lists, `generalizing`, inductive predicates such as `Ev`); chapter 07 (`rw`, `unfold`, `omega`); chapter 06 (`∀`, `∃`); structural recursion (02-03). Lesson 09-06 also uses `do` and `Except` (02-06), in a program and in a proof.

**Time:** about {{time 09 code}} on the Code lens, {{time 09 math}} on the Math lens and {{time 09 both}} on Both, generated from the lessons' estimates.

## Who finds this chapter hard, and why

- **Software engineers:** passing tests are not a specification, and termination is checked before any code runs.
- **Mathematicians:** a recursive definition needs a proof that it is well defined, usually a measure that shrinks.
- **Students:** writing both halves of a specification, and seeing why a function that does nothing meets one half.
- **Curious self-learners:** going from proofs to a program you run; 09-06 takes it one step at a time.
- **Main misconception:** "A soundness theorem is a spec." (M71)

## Lessons

[E] marks the Essentials lessons. Lessons marked [E] are on the Essentials path; 09-06 is optional on the math paths.

| ID | Lesson | What it covers |
|---|---|---|
| 09-01 | A short spec and a fast implementation | a slow spec, a fast loop, a theorem that they agree; `split`; gcd specified by divisibility |
| 09-02 [E] | Specifying a sort | `Sorted` as three rules; sorted and a permutation (`~`); the sort that returns `[]`; soundness and completeness |
| 09-03 [E] | Termination | measures, `termination_by`, `decreasing_by`; Ackermann; proving through the equation where `rfl` does not compute |
| 09-04 | `partial`, fuel and `partial_fixpoint` | three ways to run a recursion with no known measure, and what each lets you prove |
| 09-05 | Verifying `insert` | insertion sort returns a sorted list, by rule induction; `split at` on the induction hypothesis |
| 09-06 | Run it | the sort in a program; arrays; a proved core and a tested shell; a proof through an `Except` check; your own Lake project |

Also here: a Mixed item (`09-mx`), the review (`09-review`), an AI item (`09-ai1`), and Gate 09 with its twin.

## Run it

```sh
./prove check 09-01
./prove check --gate 09
```

## Skills

`intent`, `abstraction` and `evidence`.

## Elsewhere

- Web version: https://indicogni.com/learn/prove-it/09-recursion-and-specs/
- `CONCEPTS.md` (recap), `HINTS.md` (hints and rubrics), `PREDICT.md` (predictions without answers); `./prove notes 09` writes your `NOTES.md`. Solutions: `solutions/chapters/09-recursion-and-specs/`.
- Further reading: "Induction and Recursion" in [Theorem Proving in Lean 4](https://lean-lang.org/theorem_proving_in_lean4/Induction-and-Recursion/); Jeffrey C. Lagarias, "The 3x+1 problem and its generalizations", *American Mathematical Monthly* 92(1), 1985.
