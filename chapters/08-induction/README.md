---
chapter: 08
title: Induction is recursion that returns a proof
part: III
branch: spine
package: core
skills: [reading-goals, intent]
gate: true
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 08 · Induction is recursion that returns a proof

`sumTo n` adds the numbers from 1 to `n`. A test checks a formula for it on the first thousand numbers:

```lean
def sumTo : Nat → Nat
  | 0 => 0
  | n + 1 => (n + 1) + sumTo n

#guard (List.range 1000).all (fun n => 2 * sumTo n == n * (n + 1))
```

Every test passes, and 1000 and every number after it stay untested. How do you prove the formula for every `n` at once?

With a proof that works the way `sumTo` works: it handles 0, and it handles `n + 1` by calling itself on `n`. That proof is induction, and lesson 08-02 proves the formula with it.

## Before you start

**Assumed knowledge:** chapter 02 (recursive functions on `Nat` and `List`); chapter 03 (statements are types; `isEven` versus `IsEven`); chapters 04 to 06 (proof states, connectives, witnesses); chapter 07 (`rw` with equations, why `0 + n` does not compute, `omega`).

**Time:** about {{time 08 code}} on the Code lens, {{time 08 math}} on the Math lens and {{time 08 both}} on Both, generated from the lessons' estimates.

## Who finds this chapter hard, and why

- **Software engineers:** induction looks like assuming what you want to prove. It is a recursive call.
- **Mathematicians:** the induction follows the shape of the type, and Lean fixes your variables unless you ask it not to.
- **Students:** a stuck step usually means a weak hypothesis, not a false claim.
- **Curious self-learners:** read each function and its proof side by side.
- **Main misconception:** "induction assumes what you want to prove" (M38).

## Lessons

[E] marks Essentials. Each lesson has a Warm-up, a Core (code or math variant) and a read-the-proof-state item; 08-02 adds a Stretch.

| ID | Lesson | What it covers |
|---|---|---|
| 08-01 [E] | Dominoes and the recursion mirror | base case, step, hypothesis; `induction … with`; the proof as a recursive function |
| 08-02 [E] | Nat and List in the same lesson | one case per constructor; a tree's two hypotheses; open, then use the hypothesis; the `sumTo` formula |
| 08-03 | Trees: one hypothesis per child | trees in depth; a forgotten subtree; trees with a list of children |
| 08-04 [E] | When the hypothesis is too weak | accumulators; stuck is not false; `generalizing`, `revert`, `clear` |
| 08-05 | Strong and functional induction | recursion that jumps back; `fun_induction`, `fun_cases`, `Nat.strongRecOn` |
| 08-06 [E] | Inductive predicates: rules that build proofs | `Ev` by rules; `apply`, `cases`, rule induction |

Also here: the Mixed item `08-mx`, the review `08-review`, the AI item `08-ai1`, and Gate 08 with its twin. On the math lens you may take the twin first; the primary is then your retake.

## Run it

```sh
./prove check 08-01
./prove check --gate 08
```

## Skills

`reading-goals` and `intent`.

## Elsewhere

- Web version: https://indicogni.com/learn/prove-it/08-induction/
- `CONCEPTS.md` (recap), `HINTS.md` (hints and rubrics), `PREDICT.md` (predictions without answers); `./prove notes 08` writes your `NOTES.md`.
- Solutions: `solutions/chapters/08-induction/`.
