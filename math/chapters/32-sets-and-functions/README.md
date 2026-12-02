---
chapter: 32
title: Sets, functions and classical logic
part: ""
branch: math
package: math
skills: [intent, reading-goals]
gate: true
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 32 · Sets, functions and classical logic

Mathlib states Cantor's theorem in one line. Ask Lean for it:

```lean
#check @Function.cantor_surjective
```

`demos/CantorHook.lean` pins what Lean prints. Read it aloud: for every type `α`, no function from `α` to the sets of elements of `α` is surjective. For `α = ℕ`: however you list sets of natural numbers as `f 0`, `f 1`, `f 2`, …, some set is missing. What is a `Set α`, if not a type? You prove the theorem yourself in lesson 32-03, and by the end of the chapter you can say which of Lean's three standard axioms each step leans on.

## Before you start

**Assumed knowledge:** chapters 30 and 31, and from the spine the connectives and truth tables of chapter 05, the quantifiers of chapter 06, `change` (chapter 07), `revert` and `induction … using` ({{lesson 08-04}}, {{lesson 08-05}}), `simp only` ({{lesson 10-01}}) and axiom lists ({{lesson 12-05}}). Image, preimage, injective and surjective are defined from zero in lesson 32-03.

**Time:** about {{time 32 code}} on the Code lens, {{time 32 math}} on the Math lens and {{time 32 both}} on Both.

## Who finds this chapter hard, and why

- **Software engineers:** a set cannot be listed or counted by running code, and a function built by choice has no code at all.
- **Mathematicians:** "for every n ∈ ℕ" does not elaborate, because `ℕ` is a type; set identities need `ext` before automation sees them.
- **Students:** element chasing takes many small steps, each a chapter 05 connective.
- **Curious self-learners:** sets, functions, choice and quotients arrive close together; four running examples keep them concrete.
- **Main misconception:** a set is a type (M54).

## Lessons

Each lesson has a Warm-up, a Core and a read-the-proof-state item; 32-03 adds a Stretch, 32-05 a Mixed item.

| ID | Lesson | What it covers |
|---|---|---|
| 32-01 | A set is a predicate | `Set α` as a predicate in a box; `∈`, `⊆`, equal sets by `ext`; why `∀ n ∈ ℕ` fails |
| 32-02 | Set algebra by element chasing | set operations as connectives; chasing one element; what `tauto` and `aesop` see |
| 32-03 | Functions | image, preimage, injective, surjective, composition; Cantor's theorem; `convert` and `congr!` |
| 32-04 | Choice and `noncomputable` | a right inverse by `choose`; code you cannot run; `contrapose!` and `push Not` |
| 32-05 | `Finset` versus `Set`, relations and quotients | what a program can ask a set; equivalence relations; `Setoid`, `Quotient`; which axiom each step used |

Also here: `32-review`, two AI items (`32-ai1`, `32-ai2`), and Gate 32 with its twin.

## Run it

After setting up the math package (lesson 30-01), from the repository root:

```sh
./prove check 32-01
./prove check --gate 32
```

## Skills

`intent` and `reading-goals`.

## Elsewhere

- Web version: https://indicogni.com/learn/prove-it/32-sets-and-functions/
- `CONCEPTS.md` (recap), `HINTS.md` (hints, rubrics), `PREDICT.md`; `./prove notes 32` writes your `NOTES.md`.
- Solutions: `math/solutions/chapters/32-sets-and-functions/`.
- Further reading: <!-- lint-allow: number reason=a publication year --> Georg Cantor, "Über eine elementare Frage der Mannigfaltigkeitslehre" (1891); each lesson's sources are under "Read more" in `CONCEPTS.md`.
