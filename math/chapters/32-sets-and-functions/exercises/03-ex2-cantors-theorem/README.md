---
id: 32-03-ex2
tier: core
minutes: 9
lesson: 32-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Cantor's theorem

Prove Cantor's theorem for sets. The statement is locked:

```lean
theorem cantor {α : Type*} (f : α → Set α) : ¬ Function.Surjective f := by
```

It says: for every type `α` and every map `f` from `α` to the sets of elements of `α`, some set is not `f a` for any `a`. Lesson 32-03 tells the argument; the plan, step by step, is hint 2.

This item is held to the constructive axiom list (`propext` and `Quot.sound`, no `Classical.choice`), as the gate's Boolean version is: a split with `by_cases` on `a ∈ f a` also proves the theorem, but it uses excluded middle, and the check refuses it. You may state helper lemmas in the `helpers` region. `aesop`, `tauto`, `simp` and the search tactics are turned off. Mathlib's own name for this theorem is not introduced in the course, so the policy check refuses it: the proof is yours to write.

Repo path: `math/chapters/32-sets-and-functions/exercises/03-ex2-cantors-theorem/Cantor.lean`

Done when: `./prove check 32-03-ex2` prints "goal met: pass".
