<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
Writes `tick h` as `h + ⟨1 % 12, Nat.mod_lt _ (by decide)⟩`: Lean's own `+` on `Fin 12`, with `Nat.mod_lt` inside the second summand so that `names_used` is met.

Fails: the hidden check `tick_builds_pair`, which opens `tick` and asks for the pair of the number `(h.val + 1) % 12` and its proof.

lesson: 40-00
