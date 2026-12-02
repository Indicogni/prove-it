---
chapter: 06
title: Quantifiers: ∀ is a function, ∃ is a sealed pair
part: II
branch: spine
package: core
skills: [intent, reading-goals]
gate: true
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 06 · Quantifiers: ∀ is a function, ∃ is a sealed pair

Two statements about natural numbers. `∀` is read "for all" and typed `\forall`; `∃` is read "there exists" and typed `\exists`:

```lean
theorem A : ∀ n : Nat, ∃ m, m > n := by
  sorry

theorem B : ∃ m : Nat, ∀ n, m > n := by
  sorry
```

Read them aloud. A says: for every number `n` there is a number `m` above it. B says: there is one number `m` above every number `n`. Same symbols, different order. One can be proved and the other refuted. Which is which? Write your guess down, with one sentence of reason, before you start lesson 06-03.

Chapter 05 connected whole statements. This chapter lets a statement talk about *every* value or *some* value. A proof of a `∀` is a function that takes any value and returns a proof about it. A proof of an `∃` is a pair, a witness and a proof about it, sealed so that only another proof can open it.

## Before you start

**Assumed knowledge:** chapters 03 to 05: a statement is a type and a proof is a value; reading a proof state; `intro`, `apply`, `exact`, `constructor`, `have`, `obtain`, `rcases`, `exfalso`; `¬P` is `P → False`; what `Classical.em` costs. Divisibility `a ∣ b` from 03-04. No logic course is assumed.

**Time:** about {{time 06 code}} on the Code lens, {{time 06 math}} on the Math lens and {{time 06 both}} on Both, generated from the lessons' estimates.

## Who finds this chapter hard, and why

- **Software engineers:** a `∀` is proved once for an arbitrary value, never by running cases.
- **Mathematicians:** "let `n` be arbitrary" and "choose `m`" are two moves, and Lean records what a witness may depend on.
- **Students:** quantifier order changes the meaning, and negation flips each quantifier.
- **Curious self-learners:** few new tactics, but every proof now names values: some you choose, some fixed for you.
- **Main misconception:** treating quantifier order as a matter of style (M18).

## Lessons

[E] marks the Essentials lessons. Five of the six are on the Essentials path; 06-02 is on every core path. Each has a Warm-up, a Core (code or math) and a read-the-proof-state item; 06-05 adds the Stretch.

| ID | Lesson | What it covers |
|---|---|---|
| 06-01 [E] | ∀ is a function [E] | `intro` names an arbitrary value; use a `∀` by applying it; `have` against `specialize` |
| 06-02 | Bound and free names | bound and free names, renaming, shadowing and `x✝` |
| 06-03 [E] | ∃ is a sealed box [E] | witness and proof; opening with `obtain` and `rintro`; why programs cannot open it; settles B |
| 06-04 [E] | Building witnesses [E] | `⟨w, h⟩`, `exists`, `refine` with a hole; witnesses that use names in scope; settles A |
| 06-05 [E] | Order matters [E] | why the order decides A and B, and when the order does not decide a claim; what a witness may depend on; `∃` with `∧`, `∀` with `→` |
| 06-06 [E] | Negating quantified statements [E] | moving `¬` through quantifiers; the classical direction; prove or refute |

Also here: the review (`06-review`), the AI item (`06-ai1`), and Gate 06 with its twin: prove or refute each statement.

## Run it

```sh
./prove check 06-01
./prove check --gate 06
```

## Skills

`intent` and `reading-goals`.

## Elsewhere

- Web version: https://indicogni.com/learn/prove-it/06-quantifiers/
- `CONCEPTS.md` (recap), `HINTS.md` (hints and rubrics), `PREDICT.md` (predictions without answers); `./prove notes 06` writes your `NOTES.md`.
- Solutions: `solutions/chapters/06-quantifiers/`.
- Further reading: "Quantifiers and Equality" in [Theorem Proving in Lean 4](https://lean-lang.org/theorem_proving_in_lean4/Quantifiers-and-Equality/); Gerhard Gentzen's natural deduction (1935) for the rules that introduce and use `∀` and `∃`.
