<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
Writes `tick h` as `h + ⟨1, by decide⟩`, Lean's own addition on `Fin 12`, which computes the same numbers without building the pair.

Fails: the policy (`tick` must use `Nat.mod_lt`, `names_used`) and the hidden check that asks for the pair itself: the exercise is building a value of `Fin 12` with its proof.

lesson: 40-00
