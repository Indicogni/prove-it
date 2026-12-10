---
chapter: 04
title: The proof state
part: II
branch: spine
package: core
skills: [reading-goals]
gate: true
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 04 · The proof state

Two facts, `hp : p` and `hq : q`, and a goal, `p ∧ q`. The first line of this proof splits the goal into two smaller goals; the second hands over `hq`:

```lean
example (p q : Prop) (hp : p) (hq : q) : p ∧ q := by
  constructor
  exact hq
```

`hq` proves one of the two new goals. Does `exact hq` find the goal it fits, or does it work on whichever goal comes first? Lesson 04-02 opens by asking you to predict.

In chapter 03 you wrote each proof in one piece. From here on most proofs are built step by step, and between steps Lean shows a **proof state**: what you may use, above a line, and what you still have to show, below it. This chapter teaches you to read that state, predict each step's effect, and read Lean's errors. Every state shown is Lean's own output.

## Before you start

**Assumed knowledge:** chapter 03: a proof is a value of its statement (`h : p` is read "h is a proof of p"); the moves `exact`, `trivial`, `rfl` and `decide`; `sorry` and `#print axioms`; the symbol `∣` ("divides") and the two library facts from lesson 03-04. Chapter 01: `fun` and `#check`. No logic course and no proof experience are assumed.

**Time:** about {{time 04 code}} on the Code lens, {{time 04 math}} on the Math lens and {{time 04 both}} on Both, generated from the lessons' estimates.

## Who finds this chapter hard, and why

- **Software engineers:** working backward from the goal, when programs run forward; error messages that name types where you expected values.
- **Mathematicians:** each step a paper proof leaves to the reader needs a named move.
- **Students:** several goals open at once, and keeping track of which one a line works on.
- **Curious self-learners:** new symbols, such as the turnstile and the dagger, each read aloud where it first appears.
- **Main misconception:** a tactic acts on every open goal.

## Lessons

[E] marks the Essentials lessons. All six are on the Essentials path, each with a Warm-up, a Core (code or math variant) and a read-the-proof-state item; 04-05 adds a Stretch. Code variants use a document-sharing service; math variants use divisibility on `Nat`.

| ID | Lesson | What it covers |
|---|---|---|
| 04-01 [E] | Anatomy of a proof state | objects, hypotheses, the turnstile `⊢` and the goal; `exact` needs the goal's type, as Lean computes it; rules are functions; dagger names |
| 04-02 [E] | The goal stack | `constructor` splits `∧` into ordered goals; a tactic acts on the first only; the focus dot `·` |
| 04-03 [E] | Working backward: intro and apply | `intro` assumes a condition; `apply` trades the goal for a rule's conditions; SAFE and CHOICE; `assumption` |
| 04-04 [E] | Working forward: have, show and suffices | `have` names a fact for reuse; `show` checks the goal you think you have; `suffices` states the last step first |
| 04-05 [E] | Tactics build terms | a script fills holes in a term, and `#print` shows it; mixing modes; who checks |
| 04-06 [E] | Reading errors | the four parts of a message; the underline marks where Lean noticed, and the cause is often earlier |

Also here: the review (`04-review`), an AI item (`04-ai1`), and Gate 04 (a release pipeline) with its twin (divisibility), each with a paper proof. On the math lens you may take the twin first; the primary is then your retake.

## Run it

```sh
./prove check 04-01
./prove check --gate 04
```

## Skills

`reading-goals`.

## Elsewhere

- Web version: https://indicogni.com/learn/prove-it/04-the-proof-state/
- `CONCEPTS.md` (recap), `HINTS.md` (hints, rubrics), `PREDICT.md` (predictions); `./prove notes 04` writes your `NOTES.md`.
- Solutions: `solutions/chapters/04-the-proof-state/`.
- Further reading: "Tactics" in [Theorem Proving in Lean 4](https://lean-lang.org/theorem_proving_in_lean4/Tactics/).
