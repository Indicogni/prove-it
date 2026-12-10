<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
Writes `addRes d a b` as `(fun _ => a + b) (Nat.mod_lt 0 d.2)`: Lean's own `+` on `Fin d.1`, with a use of `Nat.mod_lt` that the result never needs, so that `names_used` is met. Every locked theorem still holds, because `Fin`'s `+` computes the same residue.

Fails: the hidden check `addRes_builds_pair`, which opens `addRes` and asks for the pair of the number `(a.val + b.val) % d.1` and its proof.

lesson: 40-00
