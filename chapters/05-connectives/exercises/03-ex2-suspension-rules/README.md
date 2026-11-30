---
id: 05-03-ex2
tier: core
minutes: 8
lesson: 05-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The suspension rules

The share policy has two rules. `editRule : editor → canEdit` says editors can edit. `suspendRule : suspended → ¬canEdit` says a suspended user cannot edit. Your user is suspended.

1. `cannot_edit_of_suspended`: show that the user cannot edit. One application of a rule does it.
2. `not_editor_of_suspended`: show that the user is not an editor. The first line, `intro hEditor`, is supplied, so the goal in the GAP is `False`. You need both rules: one gives `¬canEdit`, the other gives `canEdit`.

The file is `chapters/05-connectives/exercises/03-ex2-suspension-rules/SuspensionRules.lean`. A math variant of the same skill is `05-03-ex2m`; do either.

Done when: `./prove check 05-03-ex2` prints "goal met: pass".
