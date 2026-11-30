---
id: 05-04-ex2
tier: core
minutes: 8
lesson: 05-04
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The edit policy, roles swapped

The share policy has two rules about edit access. `grantRule` says an owner or an editor can edit. `needRule` says anyone who can edit is an owner or an editor. Together they say: a user can edit exactly when they are an owner or an editor.

A teammate wrote the policy with the roles in the other order, `canEdit ↔ editor ∨ owner`, and wants to know it is the same policy. Prove it from the two rules.

`constructor` and the two `case` blocks are supplied, each with its `intro`. Each GAP is one direction:

- in `case mp` you have `hEdit : canEdit`, and the goal lists the roles editor first;
- in `case mpr` you have `hRole : editor ∨ owner`, and the goal is `canEdit`.

Each direction needs an `∨` taken apart and rebuilt the other way round (05-02).

File: `chapters/05-connectives/exercises/04-ex2-the-edit-policy/EditPolicyCore.lean`. Edit only the GAP regions.

Done when: `./prove check 05-04-ex2` prints "goal met: pass".
