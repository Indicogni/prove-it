<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 20-03-st · maintainer notes

- g1: `simp [bump]` (two `getD_insert_self` rewrites, then `Nat` arithmetic). `grind [bump]` also closes it.
- Wrong answers walked: `rfl` (not definitional), `omega` (the counts are atoms), and the same `simp [bump]` on a scratch copy whose `ClientId` derives `BEq, Hashable` (unsolved, as the demo); see AUDIT-LOG/20.md, 20-03.
- Plausible wrong ANSWERS: `derived_beq = "instBEqOfDecidableEq"` (the library's `==`, which this key type does not have), `lawful_instance = "instLawfulBEq"` (the instance `DecidableEq` brings, lesson 20-02), `inserts_after_unfold = "2"` (one per `bump`; the outer unfolding copies the inner map twice). Evidence: `residue/AnswersEvidence.lean` (review round 2 replaced the earlier questions, whose answers the lesson printed).
