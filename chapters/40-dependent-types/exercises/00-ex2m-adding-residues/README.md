---
id: 40-00-ex2m
tier: core
minutes: 14
lesson: 40-00
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Adding residues

Residues modulo a positive divisor `d` are the values of `Fin d.1`: numbers below `d`, each with its proof. Here you write their sum, from this description:

> `addRes d a b` is the residue of `a + b` modulo `d`: the remainder of the sum of the two numbers on division by `d`, as a residue again.

1. Write the body of `addRes` in `AddResidues.lean`. The result is a `Fin d.1`, so build it as a pair `⟨number, proof⟩`, with its proof from `Nat.mod_lt`, as the lesson's `residue` did; the check asks for that lemma. Lean's own `+` on `Fin` would skip the step the exercise practises, and the check refuses it.
2. Prove the locked theorems `addRes_val`, which says what number is inside the sum, and `addRes_3_4_mod_5` and `addRes_2_3_mod_7`, which compute two sums, one that wraps and one that does not.
3. Write `OrderFree op` in region `s2`: the statement that an operation `op` on residues gives a result with the same number whichever order its two residues come in, for every divisor. Then prove `addRes_comm : OrderFree addRes`, and `kills_subRes`: an earlier attempt, `subRes`, which subtracts where it should add, does not satisfy your statement. Nobody grades your statement by reading it: the grader refutes it on `subRes` and applies it at every divisor and pair of residues.

Write the two fields of the divisor as `d.1` and `d.2`, the two projections of the pair (lesson 32-01); Lean prints them as `d.val` and `d.property`, and your lines may use either spelling. The fields of a residue are written `a.val` and `a.isLt`. If a locked theorem will not go through, your definition may say something other than the description: change the definition, not the theorem.

File: `chapters/40-dependent-types/exercises/00-ex2m-adding-residues/AddResidues.lean`

Done when: `./prove check 40-00-ex2m` prints "goal met: pass".
