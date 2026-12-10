---
id: 46-01-ex2
tier: core
minutes: 10
lesson: 46-01
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# No map onto a bigger space

Pairs of rationals form a space of dimension 2, and triples a space of dimension 3. Prove that no linear map from pairs reaches every triple. This exercise writes the spaces as products, `ℚ × ℚ` and `ℚ × ℚ × ℚ` (read "ℚ times ℚ", typed `\times`), not as `Fin n → ℚ`, so the lemma that gives their dimension is one lesson 46-01 did not show: finding it is part of the task. The statement is locked:

```lean
theorem no_surjection (f : ℚ × ℚ →ₗ[ℚ] ℚ × ℚ × ℚ) : ¬ Function.Surjective f := by
```

Search for the lemma in a scratch file, as lesson 46-01's IN YOUR EDITOR shows: the search tactics (`exact?`, `apply?`, `rw?`) are refused in graded files. The check asks your proof to use that lemma. Write it in `rw [...]` or `simp only [...]`: the checker counts a name only when the proof uses it as written, and a bare `simp`, which would find the lemma for you, is refused in this exercise.

The file is `math/chapters/46-mathlib-in-depth/exercises/01-ex2-no-map-onto-a-bigger-space/NoSurjection.lean`.

Done when: `./prove check 46-01-ex2` prints "goal met: pass".
