---
chapter: 21
title: Invariants in types
part: ""
branch: software
package: core
skills: [abstraction, adversarial-inputs]
gate: true
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 21 · Invariants in types

An access-log line, split on spaces, is an array of fields: method, path, status. Reading the status takes one line:

```lean
def statusOf (fields : Array String) : String := fields[2]
```

Lean refuses it:

{{output 21-invariants-in-types/demos/StatusOf}}

It asks for a proof that index 2 is in range, and nothing about an arbitrary array gives one. In 09-06 you stepped around that refusal with `?` and `!`. Here is the same read, with one change to the type of the argument, and Lean accepts it:

```lean
def statusOfLine (line : {fields : Array String // 2 < fields.size}) : String := line.val[2]
```

Where did the proof come from, and who had to supply it? This chapter answers that. A fact is checked once, where a value enters the program, and then travels inside the value's type, so every later use is safe with no check at all. You will put bounds, ranges and sums into types, build values only through functions that check them, and learn when an invariant belongs beside the type instead of inside it.

## Before you start

**Assumed knowledge:** the spine, chapters 00 to 12. In particular: arrays, `a[i]?` and `a[i]!` (09-06); `Decidable` and `if` (10-02); junk values such as `7 / 0 = 0` (12-03); `structure` (02-01); `omega`, `simp`, `split` and `rw … at`. Chapter 20 helps but is not needed. No subject knowledge outside the course is assumed.

**Time:** about {{time 21 code}} on the Code lens, {{time 21 math}} on the Math lens and {{time 21 both}} on Both, generated from the lessons' estimates.

## Who finds this chapter hard, and why

- **Software engineers:** a type that carries a proof looks like a check that runs; it is checked when Lean checks the file, and the compiled program carries no proof.
- **Mathematicians:** a subtype reads like the set `{x ∈ ℕ | x > 0}`, but its values are pairs, two of them are equal only when their numbers are (`ext`), and casts `↑` appear where paper writes nothing.
- **Students:** `if` and `if h :` look almost the same; only the second keeps the fact it checked.
- **Curious self-learners:** many notations arrive here, and each is printed by Lean and read aloud.
- **Main misconception (M59):** `Fin n` is a machine word. It is a natural number together with a proof that it is below `n`.

## Lessons

This software-branch chapter has no Essentials lessons. Each lesson has a Warm-up, a Core and a read-the-proof-state item.

| ID | Lesson | What it covers |
|---|---|---|
| 21-01 | Bounds are propositions | the plain read `xs[i]` takes a proof that `i` is in range; the four places that proof comes from; `if h :` keeps the fact a plain `if` forgets; a round-robin load balancer |
| 21-02 | Subtypes | `{n : Nat // n < 65536}` stores a value with its proof; a parser as the way in ("parse, don't validate"); equal numbers make equal ports (`ext`); `subst` |
| 21-03 | `Fin` and indices | a number below `n` with its proof, not a machine word; arithmetic that wraps at `n`; ring-buffer slots and shards; the cast `↑` and the tactics that move it |
| 21-04 | Structures that carry invariants | a proof as a field (a canary split that adds up); smart constructors that return `Option`; every operation proves the invariant again; a list that cannot be empty; proofs are erased from the program |
| 21-05 | Inside the type or beside it | one connection-pool rule kept in the type or as theorems beside plain functions; what each costs; matching and rewriting when a type mentions a value; milestone 6 of your own theorem |

Also here: a Stretch in 21-05 (the two pools agree), a Mixed item (`21-mx`, the largest weight of a pool), the review (`21-review`, a rollout split with a `sorry` in its proof field), two AI items (`21-ai1`, `21-ai2`), and Gate 21, a job queue whose capacity is in its type, with its twin, a percentage type.

## Run it

```sh
./prove check 21-01
./prove check --gate 21
```

## Skills

`abstraction` and `adversarial-inputs`.

## Elsewhere

- Web version: https://indicogni.com/learn/prove-it/21-invariants-in-types/
- `CONCEPTS.md` (recap), `HINTS.md` (hints and rubrics), `PREDICT.md` (predictions without answers); `./prove notes 21` writes your `NOTES.md`.
- Solutions: `solutions/chapters/21-invariants-in-types/`.
- Further reading: Alexis King, ["Parse, don't validate"](https://lexi-lambda.github.io/blog/2019/11/05/parse-don-t-validate/) (2019); the Lean reference manual on [subtypes](https://lean-lang.org/doc/reference/4.36.0/Basic-Types/Subtypes/) and [`Fin`](https://lean-lang.org/doc/reference/4.36.0/Basic-Types/Finite-Natural-Numbers/). <!-- lint-allow: number reason=a publication year, not a count -->
