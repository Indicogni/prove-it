---
id: CP3M-paper
tier: checkpoint
minutes: 30
lesson: 31-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Checkpoint CP3-M, paper item: a number plus its reciprocal

This part is graded by you, against `math/solutions/checkpoints/CP3M-after-33/paper/RUBRIC.md`. Write your answers on paper or in your own notes first, then open the rubric. A proof written in sentences is the form in which you will explain a result to a colleague, a reviewer or a student, and writing one is a different skill from getting Lean to accept one: you have to say what Lean's state would show without being asked, including the steps that a tactic does silently.

## 1. The proof, in prose

The claim: for every real number `x` with `x > 0`,

```lean
theorem add_inv_ge_two (x : ℝ) (hx : 0 < x) : x + 1 / x ≥ 2
```

that is, a positive number plus its reciprocal is at least 2.

Write a proof in six to twelve sentences. Start from a fact that holds for every real number, a square that is at least 0, and reach the claim. Say exactly where you use `x > 0`, and what would go wrong at that step for a negative `x`. Use words for the steps that `field_simp`, `ring` or `linarith` would do silently in Lean ("multiplying both sides by `x`, which is positive, keeps the direction of the inequality"). End with the one value of `x` where the two sides are equal, and say how your proof shows it.

## 2. What the statement does not say

1. A teammate drops the hypothesis and writes `∀ x : ℝ, x + 1 / x ≥ 2`. Give two values of `x` where it fails, of two different kinds: one that would be a counterexample on paper too, and one that exists only because of how Lean defines division (lesson 31-04). For each, compute both sides as Lean does.
2. Another teammate states it over the natural numbers: `∀ x : ℕ, 1 ≤ x → x + 1 / x ≥ 2`. Is it true? Is your proof of part 1 a proof of it? Explain in two or three sentences what `1 / x` is on ℕ, why the statement holds, and what it says about the real inequality.
3. The step of your proof where you divided by `x`, or multiplied by it: which hypothesis does it need beyond `x > 0` being somewhere in the context? In Lean, `field_simp` asks for it in the form `x ≠ 0`. What happens to the identity `x + 1 / x - 2 = (x - 1) ^ 2 / x` at `x = 0`?
