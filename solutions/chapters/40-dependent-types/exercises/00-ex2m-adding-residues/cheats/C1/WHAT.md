<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
Writes `addRes d a b` as `a + b`, Lean's own addition on `Fin d.val`, which computes the same numbers without building the pair.

Fails: the policy (`addRes` must use `Nat.mod_lt`, `names_used`) and the hidden check that asks for the pair itself: the exercise is building a value of `Fin d.val` with its proof.

lesson: 40-00
