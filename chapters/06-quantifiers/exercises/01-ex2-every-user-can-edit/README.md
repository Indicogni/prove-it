---
id: 06-01-ex2
tier: core
minutes: 8
lesson: 06-01
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Every user can edit

The share policy over users. `owner`, `editor` and `canEdit` are predicates on a type `User`: `owner u` says "user `u` owns the document". Each rule holds for every user. Fill the three GAPs.

1. `owner_or_editor_can_edit`: every owner or editor may edit. The lines `intro u h` and `rcases h with hOwner | hEditor` are supplied, so each case holds an arbitrary user `u` and one fact about `u`. In GAP g1, use the owner rule at `u`; in GAP g2, the editor rule.
2. `all_can_edit`: if every user is an editor, every user may edit. GAP g3 is the whole proof. The goal is a `∀`, so start by naming an arbitrary user; then use both hypotheses at that user.

Each theorem has its own witness at the end of the file: the theorem applied with users as numbers, which `./prove check` proves once your proofs are done.

This is the code variant. The math variant, 06-01-ex2m, practises the same skill on divisibility; do either.

Repo path: `chapters/06-quantifiers/exercises/01-ex2-every-user-can-edit/EveryUserRule.lean`

Done when: `./prove check 06-01-ex2` prints "goal met: pass".
