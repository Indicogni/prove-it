---
chapter: 43
title: Metaprogramming I: syntax and macros
part: ""
branch: mastery
package: core
skills: [evidence, abstraction]
gate: true
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 43 · Metaprogramming I: syntax and macros

One line defines a new tactic named `trust_me`. The next line uses it to prove that `1 = 2`. The word `sorry` appears nowhere in that theorem:

```lean
macro "trust_me" : tactic => `(tactic| sorry)

/-- warning: declaration uses `sorry` -/
#guard_msgs in
theorem t : 1 = 2 := by trust_me

/-- info: 'TrustMeHook.t' depends on axioms: [sorryAx] -/
#guard_msgs in
#print axioms t
```

The comments are Lean's output, pinned by `#guard_msgs` in `demos/TrustMeHook.lean`. Lean still noticed. Is every hiding place this loud? By the end you can say how Lean turns a file into terms, write your own notations, tactics and small languages, and find what someone else's macros changed.

## Before you start

**Assumed knowledge:** the spine, one branch and chapters 40 to 42; in particular the pipeline of {{lesson 04-05}}, `#print axioms` ({{lesson 03-03}}), `first`, `try` and `<;>`, and `decide`, `omega` and `grind`. Parse trees, precedence and hygiene are taught here from zero.

**Time:** about {{time 43 code}} on the Code lens, {{time 43 math}} on the Math lens and {{time 43 both}} on Both, generated from the lessons' estimates.

## Who finds this chapter hard, and why

- **Software engineers:** C macros taught you that a macro pastes text. Lean's macros rewrite syntax trees, and they keep their own names apart from yours.
- **Mathematicians:** notation feels like a matter of taste. Here, moving one precedence number turns a true theorem into a false one.
- **Students:** the new commands arrive one lesson at a time, from 43-02 to 43-04, each with its own small grammar.
- **Curious self-learners:** a file can change how the rest of itself is read. The figure in 43-01 is the map.
- **Main misconception:** macros run when the program runs (M70); then, notation is only cosmetic (M81).

## Lessons

No Essentials lessons here. Each lesson has a Warm-up, a Core (code or math variant) and a read-the-proof-state item; 43-03 adds a Stretch on each lens (the math one, `43-03-ex3m`, uses Mathlib and lives under `math/`).

| ID | Lesson | What it covers |
|---|---|---|
| 43-01 | How Lean reads a file | one command at a time; each macro expanded when the elaborator reaches it; a notation works only below its declaration; the terms behind `≠`, `¬`, `∣` and `if` |
| 43-02 | `notation` and `infix` | precedence levels and associativity as parse trees; `infixl`, `infixr`, `infix`; one number that turns a true theorem into a false one |
| 43-03 | `macro` and `macro_rules` | tactics you name; quotations and `$x`; hygiene and `h✝`; rules tried newest first |
| 43-04 | Syntax categories | a small language read into data while the file is read: formulas and firewall rules, levels, the door from `term` into the new category |
| 43-05 | What macros can hide | `sorry` behind a name, overrides of `decide` and `∣`, a hijacking instance; the audit recipe and the statement lock |

Also here: the review (`43-review`), the AI item (`43-ai1`), the Mixed item (`43-mx`), and Gate 43, a notation and two tactics checked by goals you have not seen, with its twin and a paper proof each.

## Run it

```sh
./prove check 43-01
./prove check --gate 43
```

Macros run while Lean reads a file. Read any macro you did not write before you check it.

## Skills

`evidence` and `abstraction`.

## Elsewhere

- Web version: https://indicogni.com/learn/prove-it/43-macros/
- `CONCEPTS.md`, `HINTS.md`, `PREDICT.md`; `./prove notes 43` writes your `NOTES.md`.
- Solutions: `solutions/chapters/43-macros/`.
- Further reading: [The Lean Language Reference](https://lean-lang.org/doc/reference/4.36.0/) on notations and macros; Sebastian Ullrich and Leonardo de Moura, "Beyond Notations: Hygienic Macro Expansion for Theorem Proving Languages" (IJCAR 2020). <!-- lint-allow: number reason=a publication year, not a count -->
