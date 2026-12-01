---
chapter: 01
title: Values, types and functions
part: I
branch: spine
package: core
skills: [reading-goals, adversarial-inputs]
gate: false
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 01 · Values, types and functions

Predict what Lean prints for five minus seven, once on the natural numbers (`Nat`: 0, 1, 2, …) and once on the integers (`Int`, negatives too). Write both answers down, then open the fold.

:::fold Write something before opening: what does Lean print for each?
`#eval (5 : Nat) - 7` prints {{fact 01-values-types-functions/demos/NatTruncates#natSub eval}}, and `#eval (5 : Int) - 7` prints {{fact 01-values-types-functions/demos/NatTruncates#intSub eval}}. The two lines differ in one word, the type, and so do their values; lesson 01-02 (or 01-00 on the fast lane) explains why. To see it in your editor, open `demos/NatTruncates.lean` and put the cursor at the end of each `#eval` line.
:::

Every proof in this course is about values, types and functions like these.

## Before you start

**Assumed knowledge:** chapter 00, and a workbench set up as lesson 00-05 describes. Some programming in any language, or some proof-based mathematics; you do not need both. No functional programming is assumed.

**Time:** about {{time 01 code}} minutes on the Code lens, {{time 01 math}} on the Math lens and {{time 01 both}} on Both.

**Choosing a lens:** if you already write proofs, the Math lens takes the fast lane, lesson 01-00, in place of 01-01 to 01-05. If you are new to proofs, or unsure, take lessons 01-01 to 01-05 on the Code or Both lens.

## Who finds this chapter hard, and why

- **Software engineers:** `average(4, 7)` is not a call, a two-argument function returns a function, and `Nat` subtraction never goes below zero.
- **Mathematicians:** in `Nat`, subtraction stops at zero and division rounds down; every `def` is total, so it returns a value even where the mathematics has none.
- **Students:** the notation is new; each symbol comes with its spoken reading and the keys that type it.
- **Curious self-learners:** something to run in every lesson; the first proofs, one input each, come in 01-05.
- **Main misconception:** "subtraction on natural numbers is ordinary subtraction" (M51).

## Lessons

Each lesson has a Warm-up and a Core; 01-03 to 01-05 have a code Core and a math Core, and one of the two is enough.

| ID | Lesson | Track | What it covers |
|---|---|---|---|
| 01-00 | Lean for people who write proofs, part 1 | math fast lane | 01-01 to 01-05 as a paper-to-Lean table; a pattern that holds for small n and then breaks |
| 01-01 | Expressions and `#eval` | Essentials | expressions as trees; evaluation as rewriting, where every order reaches one value |
| 01-02 | Every value has a type | Essentials | four types and `#check`; `Nat` subtraction stops at zero, division rounds down |
| 01-03 | Functions and arrows | Essentials | `def`, `→`, one space per argument, currying, `fun`, `if` |
| 01-04 | Implicit arguments | Essentials | type arguments Lean fills by matching types, never by default; `@`, `(α := …)` |
| 01-05 | A test is a theorem about one input | Essentials | `#guard`, `rfl`, `decide`; a hundred passing tests are not a proof |
| 01-06 | Names and where they live | Core | namespaces, how a short name is found, `open`, `protected`, sections |

Also here: a Stretch in 01-05 (a faster primality test) and the review `01-review` (a refund that cannot go below zero). No gate and no AI item.

## Run it

```sh
./prove check 01-01
./prove check 01-review
```

## Skills

`reading-goals` (reading what Lean prints, errors included) and `adversarial-inputs` (finding the input where `Nat` arithmetic stops meaning what you meant).

## Elsewhere

- Web version: https://indicogni.com/learn/prove-it/01-values-types-functions/
- `CONCEPTS.md` (recap and further reading), `HINTS.md` (hints), `PREDICT.md` (predictions without answers); `./prove notes 01` writes your `NOTES.md`.
- Solutions: `solutions/chapters/01-values-types-functions/`.
