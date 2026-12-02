---
chapter: 02
title: Data you define
part: I
branch: spine
package: core
skills: [abstraction, adversarial-inputs]
gate: false
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 02 · Data you define

Here is one way a login service might store a session: three yes-or-no flags.

```lean
structure Session where
  loggedIn : Bool
  expired : Bool
  revoked : Bool
```

How many different values does `Session` have? And how many of them describe a session the service can really be in: signed out, active, expired or revoked? Count before you read on; lesson 02-01 asks you to commit to a number.

Every value a type allows is a value some function must handle, including values nobody designed. This chapter builds types of your own, takes their values apart case by case, and shapes them so that a meaningless value cannot be written. It ends with how Lean finds `+`, `==` and a printer for your type, and with failure and state written as ordinary values.

## Before you start

**Assumed knowledge:** chapter 01, or lesson 01-00 on the fast lane: `#eval`, `#check`, `def`, `fun`, `if … then … else`, implicit arguments, and tests written with `#guard` and `example … := rfl`. No functional programming and no proof experience are assumed.

**Time:** about {{time 02 code}} on the Code lens, {{time 02 math}} on the Math lens and {{time 02 both}} on Both, generated from the lessons' estimates.

## Who finds this chapter hard, and why

- **Software engineers:** a structure value has no identity and no methods; `s.loggedIn` is a function applied to a value, and changing a field builds a new value.
- **Mathematicians:** a type is defined by how its values are built, and it can hold more values than the objects you meant; Lean does not identify two of them for you.
- **Students:** recursion on a list or a tree reads as circular until you watch one evaluation unfold step by step, which 02-03 does.
- **Curious self-learners:** many keywords arrive in one chapter; each lesson adds a few, and one running example, the session, ties them together.
- **Main misconception:** "a structure value is an object with an identity" (M57).

## Lessons

[E] marks the Essentials lessons. 02-01, 02-02, 02-03 and 02-05 are Essentials; 02-04 and 02-06 are Core. 02-00, the math fast lane, replaces 02-01 to 02-04 for readers who already write proofs, and opens with a placement check. No lesson here proves a theorem: you write programs, and the checks evaluate them.

| ID | Lesson | What it covers |
|---|---|---|
| 02-00 | Lean for people who write proofs, part 2 | structures as products (fractions); inductive types as freely generated (remainders mod 5, Peano numbers, trees); definitions by cases and by recursion; types without junk (`Int`, `Mod5`) |
| 02-01 [E] | Structures, and counting inhabitants | three ways to build a value; the dot as a function call; counting values by multiplying; zombie sessions; values without identity |
| 02-02 [E] | Inductive types are trees | constructors; enums, `Option`, `List` and `Nat` as finite trees; a constructor stores, it does not compute |
| 02-03 [E] | Pattern matching and structural recursion | `match`, rows tried in order, missing cases refused, wildcards and typos; recursion on the pieces of a value; `∘` and `\|>` |
| 02-04 | Make illegal states unrepresentable | constructors that carry their own data; expiry computed, not stored; two zeros; what a type still cannot say |
| 02-05 [E] | How Lean finds `+`, `==` and a printer: classes and instances | classes, instances and instance search; numerals and `OfNat`; `==`, printers and `deriving`; the `[ ]` binder |
| 02-06 | Effects as values: `Option`, `Except`, `State` and `do` | failure as a value; bind, and `do` as a chain of binds; a state passed from step to step |

Each lesson has a Warm-up and a Core exercise, the Core in a code and a math variant (02-00 and 02-04 have one Core); 02-03 adds a Stretch. Also here: the review `02-review` (an access table whose wildcard hides a case) and the AI item `02-ai1` (an assistant's fix for the session type). Chapter 02 has no gate.

## Run it

```sh
./prove check 02-01
./prove check 02-review
./prove check 02-ai1
```

**Trying an answer.** To try an answer before you check it, add lines such as `#eval …` in the playground or in a scratch copy of the exercise file, and read Lean's answer beside each. Delete every line you added outside the GAPs before you run `./prove check`: it refuses edits outside them.

**Your notes.** `./prove notes 02` writes `chapters/02-data-you-define/NOTES.md` once, with one section per lesson and the three EXPLAIN IT prompts of a lesson that proves nothing. The review and the AI item ask you to add a heading of your own at the end.

## Skills

`abstraction` (choosing a type that says what you mean) and `adversarial-inputs` (the values nobody planned for).

## Elsewhere

- Web version: https://indicogni.com/learn/prove-it/02-data-you-define/
- `CONCEPTS.md` (recap and further reading), `HINTS.md` (hints), `PREDICT.md` (predictions without answers); `NOTES.md` as above.
- Solutions: `solutions/chapters/02-data-you-define/`.
