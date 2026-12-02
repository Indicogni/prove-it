---
chapter: 03
title: A statement is a type, a proof is a value
part: II
branch: spine
package: core
skills: [reading-goals, evidence]
gate: true
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 03 · A statement is a type, a proof is a value

Here is a theorem that says two plus two is five. Where its proof should be, it has the word `sorry`. The comment above the last command is what Lean printed for it:

```lean
theorem two_plus_two : 2 + 2 = 5 := sorry

/-- info: 'TwoPlusTwo.two_plus_two' depends on axioms: [sorryAx] -/
#guard_msgs in
#print axioms two_plus_two
```

The file builds with a warning:

{{output 03-statements-are-types/demos/TwoPlusTwo}}

So what did Lean accept: the claim that two plus two is five, or something smaller? This chapter answers that, one idea at a time.

A claim such as `2 + 2 = 5` is a **statement**, and in Lean a statement is a type. A **proof** of it is a value of that type, as `3` is a value of the type `Nat`. A false statement is still a statement, still a type; it has no proof. `sorry` stands in for a value nobody built, and the `#print axioms` line names the price.

## Before you start

**Assumed knowledge:** chapters 01 and 02, or the fast-lane lessons 01-00 and 02-00: `#eval`, `#check`, `def`, `fun`, `theorem`, the tactics `rfl` and `decide` (lesson 01-05), structures and `⟨…⟩` (lesson 02-01), pattern matching (lesson 02-03), and classes such as `DecidableEq` (lesson 02-05). No logic course and no proof experience are assumed.

**Time:** about {{time 03 code}} on the Code lens, {{time 03 math}} on the Math lens and {{time 03 both}} on Both, generated from the lessons' estimates.

## Who finds this chapter hard, and why

- **Software engineers:** a statement you cannot run; `=` that is not `==`; a `Bool` that is `true` and still is not a proof.
- **Mathematicians:** a statement and its truth value are different objects, and a proof is a term you can name, pass and print.
- **Students:** knowing what counts as a step, and writing one claim in prose, in logic and in Lean.
- **Curious self-learners:** many new words at once (proposition, proof term, axiom); each is defined where it first appears.
- **Main misconception:** a proposition is a boolean (M3).

## Lessons

[E] marks the Essentials lessons. All four are on the Essentials path. Each has a Warm-up and a Core (code or math variant); 03-02 adds a Stretch.

| ID | Lesson | What it covers |
|---|---|---|
| 03-01 [E] | Prop is not Bool | a `Bool` is computed; a statement (`Prop`) holds when it has a proof; `=` versus `==`; decision procedures and `decide`; claims about fixed values by `rfl` or `decide`; reading `h : P` aloud |
| 03-02 [E] | A proof is a value | a theorem names a value whose type is a statement; a proof of "and" is a pair, of "implies" a function; `exact`, `trivial`; why `true` is not a proof |
| 03-03 [E] | Holes and what they cost | `sorry` and the axiom `sorryAx`; how a hole spreads, silently; reading `#print axioms`; `_`, a hole Lean fills |
| 03-04 [E] | What counts as a proof | the four-question rubric for a proof; one claim in three languages, prose, logic and Lean; the proof patterns; `∣` and two library facts; the proof-patterns map; a first paper proof; milestone 2 of your own theorem |

Also here: the review (`03-review`), an AI item (`03-ai1`), and Gate 03 (claims about numbers) with its twin (claims about lists).

## Run it

```sh
./prove check 03-01
./prove check --gate 03
```

## Skills

`reading-goals` and `evidence`.

## Elsewhere

- Web version: https://indicogni.com/learn/prove-it/03-statements-are-types/
- `CONCEPTS.md` (recap), `HINTS.md` (hints and rubrics), `PREDICT.md` (predictions without answers); `./prove notes 03` writes your `NOTES.md`.
- Solutions: `solutions/chapters/03-statements-are-types/`.
- Further reading: "Propositions and Proofs" in [Theorem Proving in Lean 4](https://lean-lang.org/theorem_proving_in_lean4/Propositions-and-Proofs/); Philip Wadler, "Propositions as Types", Communications of the ACM 58(12), 2015, for the history of the idea behind this chapter.
