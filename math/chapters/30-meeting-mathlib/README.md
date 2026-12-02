---
chapter: 30
title: Meeting Mathlib
part: ""
branch: math
package: math
skills: [search, reading-goals]
gate: true
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 30 · Meeting Mathlib

An inequality from school algebra, for any two real numbers `a` and `b`:

```lean
theorem two_squares (a b : ℝ) : 2 * a * b ≤ a ^ 2 + b ^ 2 := by
  sorry
```

On paper it takes two lines: `(a - b) ^ 2` is never negative, so expand it. In Lean it can take one, because Mathlib, the community's library of formalized mathematics, already contains this fact. Under what name? Mathlib is far too large to browse, and a fact is only useful once you can name it.

This chapter sets up Mathlib and shows what changes when a file imports it. Then it teaches the skill the whole Mathematics path depends on: guess a name from the naming convention, climb a search ladder when the guess fails, see how Lean decides that the reals are a field, and spot the invisible difference when a lemma that looks right will not apply.

## Before you start

**Assumed knowledge:** the spine, chapters 00 to 12, or the math-express list; in particular classes and instances (02-05), `exists` (06-04), `rw` (07-02), `simp` (10-01) and the search ladder (11-03). Mathematics: school algebra. Groups appear only as a line to read; lesson 36-00 teaches them.

**Setup:** lesson 30-01 runs `cd math && lake exe cache get` once. `START.md` lists the disk space and memory it needs.

**Time:** about {{time 30 code}} on the Code lens, {{time 30 math}} on the Math lens and {{time 30 both}} on Both, generated from the lessons' estimates.

## Who finds this chapter hard, and why

- **Software engineers:** one Mathlib lemma serves every type with the right structure; its square-bracket arguments say which structure.
- **Mathematicians:** the mathematics is familiar; finding the name, and noticing an invisible cast, is the new work.
- **Students:** the search tools print long answers; the skill is reading the one line that matters.
- **Curious self-learners:** a large download and a slower first file, then the tools you know at a larger scale.
- **Main misconception (M50):** finding lemma names means memorizing Mathlib.

## Lessons

| ID | Lesson | What it covers |
|---|---|---|
| 30-01 | Setting up the math package, and what changes | the one-time download, `ℕ` `ℤ` `ℚ` `ℝ`, and `use`, `by_contra`, `push Not` |
| 30-02 | Names you can guess | reading a lemma's name and card from its conclusion |
| 30-03 | The search ladder at Mathlib scale | searches compare the goal as written, so restate it and search again |
| 30-04 | How Lean knows ℝ is a field | square brackets as questions that instance search answers |
| 30-05 | Hidden differences | what the printer leaves out: a cast, a type, `≥`, `Set` against `Finset`, a definition |

Also here: a Stretch in 30-05, a Mixed item (`30-mx`), the review (`30-review`), two AI items (`30-ai1`, `30-ai2`), and Gate 30 with its twin.

## Run it

```sh
./prove check 30-01
./prove check --gate 30
```

## Skills

`search` and `reading-goals`.

## Elsewhere

- Web version: https://indicogni.com/learn/prove-it/30-meeting-mathlib/
- `CONCEPTS.md` (recap), `HINTS.md` (hints and rubrics), `PREDICT.md` (predictions without answers); `./prove notes 30` writes your `NOTES.md`. Solutions: `math/solutions/chapters/30-meeting-mathlib/`.
- Further reading: Mathlib's [naming conventions](https://mathlib.org/contribute/naming.html); [Mathematics in Lean](https://leanprover-community.github.io/mathematics_in_lean/), chapter 2; [Loogle](https://loogle.lean-lang.org/).
