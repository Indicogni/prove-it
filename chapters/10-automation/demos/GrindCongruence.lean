-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# GrindCongruence
Lesson 10-03. Equal inputs give equal outputs: from `a = b` and `f b = c`, conclude `f a = c`.
`grind` closes it by congruence closure. `simp_all` closes it by rewriting `a` to `b` in the
goal. `omega` cannot: to `omega`, `f a` and `f b` are two unrelated unknown numbers, and its
report (pinned with `#guard_msgs`) lists them as separate atoms.
-/
namespace GrindCongruence

theorem by_grind (f : Nat → Nat) (a b c : Nat) (h1 : a = b) (h2 : f b = c) : f a = c := by
  grind

theorem by_simp_all (f : Nat → Nat) (a b c : Nat) (h1 : a = b) (h2 : f b = c) : f a = c := by
  simp_all

/--
error: omega could not prove the goal:
a possible counterexample may satisfy the constraints
  g ≥ 0
  e ≥ 0
  e - g ≥ 1
  d ≥ 0
where
 d := ↑b
 e := ↑c
 g := ↑(f a)
-/
#guard_msgs in
example (f : Nat → Nat) (a b c : Nat) (h1 : a = b) (h2 : f b = c) : f a = c := by
  omega

/-- Congruence reaches through several layers: equal inputs, then equal results of `g`. -/
theorem nested (f g : Nat → Nat) (a b : Nat) (h1 : a = b) : g (f a) = g (f b) := by
  grind

end GrindCongruence
