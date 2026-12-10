---
id: 40-00-ex1
tier: warm-up
minutes: 6
lesson: 40-00
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# A positive divisor

`PositiveDivisor.lean` supplies the residue map of lesson 40-00: `residue d n` is the remainder of `n` on division by a positive divisor `d`, returned as a value of `Fin d.1`, a number together with a proof that it is below `d`. The divisor itself is a pair, a number and a proof that it is positive. The statements are written; every proof is yours.

1. `residue_val`: the number inside a residue is the remainder `n % d.1`.
2. `residue_lt`: the number inside a residue is below the divisor. A value of `Fin d.1` already carries this fact.
3. `residue_23_mod_7`: one residue, computed.
4. `one_le`: every positive divisor is at least 1. The fact you need is inside `d`. Take it apart, as the lesson's lab did.
5. `residue_val_congr`: two numbers with the same remainder have residues with the same number inside. The witness below it applies your theorem to 2 and 17 modulo 5, so the hypothesis can hold.

The file writes the two fields of a subtype value as `d.1` and `d.2`, the two projections of the pair (lesson 32-01); Lean prints them as `d.val` and `d.property`, and your lines may use either spelling. `omega`, `grind` and `simp_all` are turned off in this exercise: each proof is one or two steps without them, and the steps are the skill.

File: `chapters/40-dependent-types/exercises/00-ex1-a-positive-divisor/PositiveDivisor.lean`

Done when: `./prove check 40-00-ex1` prints "goal met: pass".
