---
chapter: 10
title: Automation, honestly
part: III
branch: spine
package: core
skills: [evidence, reading-goals]
gate: true
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 10 · Automation, honestly

Two theorems about subtracting one and adding it back, each proved by `omega` (lesson 07-05):

```lean src=chapters/10-automation/demos/OmegaHook.lean
theorem sub_add_one (x : Nat) : x - 1 + 1 = x := by
  omega
```

```lean src=chapters/10-automation/demos/OmegaHook.lean
theorem sub_add_one_of_pos (x : Nat) (h : 0 < x) : x - 1 + 1 = x := by
  omega
```

Lean rejects the first one:

{{output 10-automation/demos/OmegaHook}}

The second theorem passes. One hypothesis made the difference. The message names no input, and there is no definition to unfold. What did `omega` need, how would you find out, and why does its report say so little? Lesson 10-02 answers all three.

Until now, `decide` and `omega` were black boxes. This chapter opens them and adds `simp` and `grind`: each is a procedure with a rule that says what it closes, how it fails and what its report means. The last lesson asks you to say, after automation closes a goal, why it is true.

## Before you start

**Assumed knowledge:** `rw` and the library lemmas (07-02), `omega` as a black box (07-05), `decide` on closed statements (01-05, 03-01), `Decidable` and `deriving DecidableEq` (02-05, 03-01), `induction` and `sumTo` (chapter 08), `Sorted` (09-02). No knowledge of how a tactic is implemented is assumed.

**Time:** about {{time 10 code}} on the Code lens, {{time 10 math}} on the Math lens and {{time 10 both}} on Both, generated from the lessons' estimates.

## Who finds this chapter hard, and why

- **Software engineers:** a `simp` that passes today and breaks after a library upgrade.
- **Mathematicians:** routine-looking arithmetic that `omega` refuses, because a product of two variables is outside its territory.
- **Students:** a green check feels like understanding until you try to explain the step.
- **Curious self-learners:** long failure reports. Each lesson reads one, line by line.
- **Main misconception:** `simp` is magic and always safe (M44).

## Lessons

[E] marks the Essentials lessons. Essentials: 10-01, 10-02 and 10-05. Each lesson has a Warm-up, a Core (code or math variant) and a read-the-proof-state item; 10-05 adds a Stretch.

| ID | Lesson | What it covers |
|---|---|---|
| 10-01 [E] | `simp` is `rw` in a loop with a stopping rule | the simp set, normal forms, `simp only`, shrinking a `simp?` call |
| 10-02 [E] | Deciders: `decide`, `Decidable`, `omega` | three outcomes; an instance as a `Bool` with evidence; `omega`'s atoms |
| 10-03 | `grind` | buckets, e-matching, arithmetic; a black box versus a real counterexample |
| 10-04 | `try?` and the suggestion workflow | ask, read, shrink, explain; `try` and `first` |
| 10-05 [E] | When automation hides the idea | the residue; normalise, then decide; the fact behind every automated line |

Also here: review `10-review`, AI items `10-ai1` (a proof that broke) and `10-ai2` (a proof to accept, with evidence), mixed item `10-mx`, and Gate 10 (pick the tool whose territory fits) with its twin. On the math lens you may take the twin first; the primary is then your retake.

## Run it

```sh
./prove check 10-01
./prove check --gate 10
```

## Skills

`evidence` and `reading-goals`.

## Elsewhere

- Web version: https://indicogni.com/learn/prove-it/10-automation/
- `CONCEPTS.md` (recap), `HINTS.md` (hints and rubrics), `PREDICT.md` (predictions, no answers); `./prove notes 10` writes your `NOTES.md`.
- Solutions: `solutions/chapters/10-automation/`.
- Further reading: the [Lean reference manual](https://lean-lang.org/doc/reference/4.36.0/) on `simp`, `decide`, `omega` and `grind`; Pugh, "The Omega test" (1991); Nelson and Oppen, "Fast decision procedures based on congruence closure" (1980).
