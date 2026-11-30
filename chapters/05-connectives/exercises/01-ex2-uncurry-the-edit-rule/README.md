---
id: 05-01-ex2
tier: core
minutes: 8
lesson: 05-01
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Uncurry the edit rule

The share policy's edit rule, written two ways. Fill both GAPs.

1. `uncurry_rule`: you have the rule as two arrows, `rule : signedIn → editor → canEdit`, and must prove the rule with one paired condition, `signedIn ∧ editor → canEdit`. The line `intro h` is supplied, so the context holds `h : signedIn ∧ editor`. Take the pair apart, then feed both halves to `rule`.
2. `signed_in_of_edit`: the rule `canEdit → signedIn ∧ editor` says that anyone who may edit is a signed-in editor. You know `hEdit : canEdit`. Prove `signedIn`. Calling `rule` on `hEdit` gives a pair; you need its first half.

Each theorem has its own witness at the end of the file: the theorem applied to concrete truth values, which `./prove check` proves once your proofs are done (lesson 05-05 explains why).

This is the code variant. The math variant, 05-01-ex2m, practises the same skill on divisibility; do either.

Repo path: `chapters/05-connectives/exercises/01-ex2-uncurry-the-edit-rule/EditRuleShapes.lean`

Done when: `./prove check 05-01-ex2` prints "goal met: pass".
