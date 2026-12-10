---
chapter: 12
title: Statements that say what you mean, and what Lean actually checked
part: III
branch: spine
package: core
skills: [intent, evidence, acceptance]
gate: true
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 12 · Statements that say what you mean, and what Lean actually checked

Two files; both build with no error and no warning. The first proves that a sort's output is always sorted:

```lean
/-- `ys` is sorted: every element is at most every element after it. -/
def Sorted (ys : List Nat) : Prop := ys.Pairwise (· ≤ ·)

/-- The teammate's sort. -/
def mySort (_xs : List Nat) : List Nat := []

theorem mySort_sorted (xs : List Nat) : Sorted (mySort xs) := by
  simp [mySort, Sorted]
```

The second declares a principle and uses it:

```lean
/-- A basic principle, declared without proof. -/
axiom cheat : 1 = 2

theorem one_eq_two : 1 = 2 := cheat
```

The kernel checked both. Is `mySort` a verified sort? Is `1 = 2` a theorem? Lessons 12-01 and 12-05 answer.

*Lean checks the proof. You own the statement.* The chapter ends with an audit you can run on anyone's proof, and with the choice of a branch.

## Before you start

**Assumed knowledge:** chapters 03 to 07 (statements as types, the proof state, the connectives, `∀` and `∃`, `omega`); `induction` from 08-01; `simp` from 10-01; `#check` and `exact?` from 11-03. Chapter 09 is not assumed.

**Time:** about {{time 12 code}} on the Code lens, {{time 12 math}} on the Math lens and {{time 12 both}} on Both, generated from the lessons' estimates.

## Who finds this chapter hard, and why

- **Software engineers:** a green build starts the review, and a spec is judged by the wrong code it rejects.
- **Mathematicians:** a true, proved statement can be the wrong one, and `7 / 0 = 0` can make an unguarded claim say what paper denies.
- **Students:** vacuous truth and junk values look like tricks until witnesses and guards make them routine checks.
- **Curious self-learners:** the trust ladder names what "verified" rests on.
- **Main misconception (M1):** a file that Lean accepts holds a correct program or result.

## Lessons

[E] marks the Essentials lessons. 12-04 is on the core paths, the rest on Essentials.

| ID | Lesson | What it covers |
|---|---|---|
| 12-01 [E] | A proof is only as good as its statement | the always-empty sort; the statement card; kills |
| 12-02 [E] | Vacuity and witnesses | hypotheses that clash; a witness |
| 12-03 [E] | Junk values | `7 / 0 = 0`; guards; the paper-reading rule |
| 12-04 | Mutants and kills | `./prove mutate`; kills and families |
| 12-05 [E] | The trust ladder | the checks from build to comparator |
| 12-06 [E] | Audit someone else's proof, then choose your branch | six audit questions; a verdict with evidence; the branches |

Also: `12-review`, three AI items, `12-mx`, and Gate 12 with its twin. On the math lens you may take the twin first; the primary is then your retake. Checkpoint CP2 follows.

## Run it

```sh
./prove check 12-01
./prove check --gate 12
```

## Skills

`intent`, `evidence` and `acceptance`.

## Elsewhere

- Web version: https://indicogni.com/learn/prove-it/12-honest-statements/
- `CONCEPTS.md`, `HINTS.md`, `PREDICT.md`; `./prove notes 12` writes your `NOTES.md`.
- Solutions: `solutions/chapters/12-honest-statements/`.
- Further reading: DeMillo, Lipton and Sayward, "Hints on Test Data Selection" (IEEE Computer, 1978); "Axioms and Computation" in [Theorem Proving in Lean 4](https://lean-lang.org/theorem_proving_in_lean4/Axioms-and-Computation/). <!-- lint-allow: number reason=a publication year, not a count -->
