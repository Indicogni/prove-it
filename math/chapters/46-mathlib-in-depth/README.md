---
chapter: 46
title: Mathlib in depth
part: ""
branch: mastery
package: math
skills: [search, abstraction, acceptance]
gate: true
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 46 · Mathlib in depth

You need a fact about linear maps, and you have never opened Mathlib's linear algebra. Here is a theorem from that part of the library: no linear map from three-dimensional rational space to two-dimensional rational space is one-to-one.

```lean src=math/chapters/46-mathlib-in-depth/examples/NoInjection.lean
theorem no_injection (f : (Fin 3 → ℚ) →ₗ[ℚ] (Fin 2 → ℚ)) : ¬ Function.Injective f := by
  intro hf -- @at s1
  have h1 := LinearMap.finrank_range_add_finrank_ker f -- @at s2
  have h2 := Submodule.finrank_le (LinearMap.range f) -- @at s3
  rw [LinearMap.ker_eq_bot.mpr hf] at h1 -- @at s4
  rw [finrank_bot] at h1 -- @at s5
  rw [Module.finrank_fin_fun] at h1 -- @at s6
  rw [Module.finrank_fin_fun] at h2 -- @at s7
  omega -- @at s8
```

The proof re-proves nothing. It finds the rank–nullity theorem and the lemmas around it, then counts dimensions. Where would you start looking for those names? Why does Mathlib's version, stated with natural-number dimensions, ask for a hypothesis your textbook states once, at the top of the chapter, and then stops repeating? And once you can work in an area, how do you add to it so that Mathlib's reviewers say yes?

This chapter teaches the skill that transfers to any area: how to enter one on your own, and how to contribute to it. The course does not cover every area of mathematics; its Coverage page (https://indicogni.com/learn/prove-it/coverage/) maps the rest to primary resources.

## Before you start

**Assumed knowledge:** Mathlib's names and the search ladder ({{lesson 30-03}}), injective and surjective functions ({{lesson 32-03}}), `ZMod n` ({{lesson 33-04}}), Mathlib's hierarchy ({{lesson 36-02}}), kernels of homomorphisms ({{lesson 36-03}}), and deprecation warnings (chapter 42). Lesson 46-01 builds vector spaces, kernels and dimension from the start.

**Setup:** the math package, as in lesson 30-01 (`cd math && lake exe cache get`, once).

**Time:** about {{time 46 code}} on the Code lens, {{time 46 math}} on the Math lens and {{time 46 both}} on Both. The chapter is on the Mastery (mathematics) path.

## Who finds this chapter hard, and why

- **Software engineers:** Mathlib states linear algebra for modules over rings, not for arrays of numbers, and an instance you need may live in a file you did not import.
- **Mathematicians:** Mathlib has two dimensions: the cardinal `Module.rank`, for which rank–nullity holds for every vector space (in Mathlib: over any ring with `HasRankNullity`), and the natural number `Module.finrank`, which is 0 on an infinite-dimensional space, so its rank–nullity needs a finite-dimensional source.
- **Students:** linear algebra may be new. The parity check and the map from ℚ³ to ℚ² are small enough to compute by hand.
- **Curious self-learners:** contributing is a process with written rules: names, docstrings, linters, deprecations and reviewers. A green build is where it starts.
- **Main misconception:** reading a Mathlib definition as the textbook definition (M56, revisited).

## Lessons

| ID | Lesson | What it covers |
|---|---|---|
| 46-01 | Entering an unfamiliar Mathlib area | four questions in order (folder, definitions and structures, API lemmas, bridge lemmas); rank–nullity as a tool; `rank` and `finrank`; an instance that is in Mathlib but not in your file |
| 46-02 | Your first Mathlib PR | the path of a pull request; names, docstrings and linters; a renamed shipped name kept as a dated deprecated alias; what a reviewer still asks |

Also here: `46-mx` (codewords modulo a prime), the review `46-review`, the AI item `46-ai1`, and Gate 46 with its twin.

## Run it

```sh
./prove check 46-01
./prove check --gate 46
```

## Skills

`search`, `abstraction` and `acceptance`.

## Elsewhere

- Web version: https://indicogni.com/learn/prove-it/46-mathlib-in-depth/
- `CONCEPTS.md` (recap), `HINTS.md` (hints and rubrics), `PREDICT.md` (predictions without answers); `./prove notes 46` writes your `NOTES.md`. Solutions: `math/solutions/chapters/46-mathlib-in-depth/`.
- Further reading: the chapter "Linear algebra" of [Mathematics in Lean](https://leanprover-community.github.io/mathematics_in_lean/) by Jeremy Avigad and Patrick Massot; Mathlib's [guide to contributing](https://mathlib.org/contribute/how-to-contribute.html), [naming convention](https://mathlib.org/contribute/naming.html), [style guide](https://mathlib.org/contribute/style.html) and [documentation style](https://mathlib.org/contribute/doc.html).
