---
id: 06-01-ex2
tier: core
minutes: 8
lesson: 06-01
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Every user can edit

The share policy over users, first as rules about predicates, then as code. Fill the three GAPs.

1. `owner_or_editor_can_edit`: `owner`, `editor` and `canEdit` are predicates on a type `User`: `owner u` says "user `u` owns the document". Each rule holds for every user. Every owner or editor may edit. The lines `intro u h` and `rcases h with hOwner | hEditor` are supplied, so each case holds an arbitrary user `u` and one fact about `u`. In GAP g1, use the owner rule at `u`; in GAP g2, the editor rule.
2. `suspended_team_cannot_edit`: now `canEdit` is the function of 05-04-ex2, and a `User` is a structure with a `role` and a `status`. If everyone on the list `team` is suspended, nobody on `team` can edit. GAP g3 is the whole proof. The goal is a `∀ u ∈ team`, so start by naming a user on the team; `intro` gives you the user and the fact that it is on the list. Then use `allSuspended` at that user, and feed what it gives to the supplied theorem `suspended_cannot_edit`.

Each theorem has its own witness at the end of the file, which `./prove check` proves once your proofs are done: the first theorem applied with users as numbers, the second applied to a team of a suspended owner and a suspended viewer.

This is the code variant. The math variant, 06-01-ex2m, practises the same skill on divisibility; do either.

Repo path: `chapters/06-quantifiers/exercises/01-ex2-every-user-can-edit/EveryUserRule.lean`

Done when: `./prove check 06-01-ex2` prints "goal met: pass".
