---
chapter: 44
title: Metaprogramming II: writing tactics
part: ""
branch: mastery
package: core
skills: [evidence, abstraction]
gate: true
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 44 · Metaprogramming II: writing tactics

A billing service, a permissions table, a configuration format: each brings hundreds of small proof obligations that differ only in names and numbers. Proving them one at a time is copy and paste. A tactic that proves the whole family is a program, written once and checked every time it runs. `simp`, `omega` and `grind` are programs of this kind, written by Lean's authors. This chapter shows how such a program works, so that you can write your own.

The smallest family is one you met in chapter 05. `decide` proves that swapping the sides of a Boolean "and" changes nothing, for every pair of Booleans:

```lean
theorem band_swap : ∀ p q : Bool, (p && q) = (q && p) := by
  decide
```

Ask the same question about propositions and it refuses (`demos/DecideHook.lean`):

```lean
/--
error: failed to synthesize
  Decidable (∀ (p q : Prop), p ∧ q → q ∧ p)

Hint: Additional diagnostic information may be available using the `set_option diagnostics true` command.
-/
#guard_msgs in
example : ∀ p q : Prop, p ∧ q → q ∧ p := by
  decide
```

The statement is true, and `grind` proves it in one line (`demos/GrindHook.lean`). Here you write tactics that prove it too, and you see why their proofs can be trusted.

A tactic reads the goal as data and builds a term, which the kernel checks like any other proof. You will write two. One searches for the proof as you would by hand (44-03). The other turns the goal into data that a `Bool` function decides, and lets the kernel run that function (44-04); in that lesson's Stretch, your version proves the statement exactly as written above. The last lesson asks what a tactic that runs without errors has shown.

## Before you start

**Assumed knowledge:** chapter 43 (syntax, `macro`, quotations, hygiene); `do` and `StateT` (02-06); definitional equality (07-01); `simp` and `grind` (10-01, 10-03); the kernel and `#print axioms` ({{lesson 12-05}}, {{lesson 41-05}}). Paths that skipped arrays (09-06) or `grind` (10-03) get those lessons before chapter 40.

**Time:** about {{time 44 code}} on the Code lens, {{time 44 math}} on the Math lens and {{time 44 both}} on Both.

**Safety:** every file here imports `Lean`, and your elaborators run while Lean checks the file. Read code before you run it (the safe-AI checklist, 00-05).

## Who finds this chapter hard, and why

- **Software engineers:** the monads are familiar; new is that the kernel catches a wrong program later, far from the faulty line.
- **Mathematicians:** light mathematics, heavy bookkeeping: syntax trees, numbered bound variables, `do` notation.
- **Students:** four monads and a large library at once; each lesson gives a table of the functions it uses, with a plain reading of each.
- **Curious self-learners:** a tactic is an untrusted program, and the kernel checks what it builds.
- **Main misconception (M8):** the tactic decides whether a proof is right.

## Lessons

No Essentials lessons here. Each lesson has a Warm-up, a Core (code or math variant) and a read-the-state item.

| ID | Lesson | What it covers |
|---|---|---|
| 44-01 | The monad stack | four monads and what each one holds; a goal is an `Expr`; running `MetaM` with `#eval` |
| 44-02 | Inspecting and building terms | `whnf`, `inferType`, `isDefEq`, `mkAppM`, quotations; a first term elaborator |
| 44-03 | A first tactic | get the goal, fill it, replace it; `withMainContext`; error messages that help |
| 44-04 | Proof by reflection | the goal as data, a `Bool` decider, a soundness theorem, the kernel's check |
| 44-05 | Extending automation safely | simprocs, `grind` patterns, testing a tactic and its axioms |

Also here: two Stretch items (44-03 and 44-04), the review (`44-review`), an AI item (`44-ai1`), the Mixed item (`44-mx`), and Gate 44 (a tactic for sums of natural numbers) with its twin (list appends). The `reflect` capstone extends 44-04's tactic.

## Run it

```sh
./prove check 44-01
./prove check --gate 44
```

## Skills

`evidence` and `abstraction`.

## Elsewhere

Web version: https://indicogni.com/learn/prove-it/44-writing-tactics/. `CONCEPTS.md` recaps, `HINTS.md` holds hints and rubrics, and `./prove notes 44` writes your `NOTES.md`. Solutions: `solutions/chapters/44-writing-tactics/`. Further reading: the [Lean reference manual](https://lean-lang.org/doc/reference/4.36.0/) for this course's Lean, and the core sources at the [v4.36.0 tag](https://github.com/leanprover/lean4/tree/v4.36.0/src/Lean/Meta); [Metaprogramming in Lean 4](https://leanprover-community.github.io/lean4-metaprogramming-book/), a community book, for a longer tour of the same API. On reflection: Samuel Boutin, "Using reflection to build efficient and certified decision procedures", TACS 1997, LNCS 1281, an early and influential account of reflection for certified decision procedures in Coq (the `ring` tactic); John Harrison, "Metatheory and reflection in theorem proving: a survey and critique", technical report, 1995, for the longer history. <!-- lint-allow: number reason=publication years and a series number, not counts -->
