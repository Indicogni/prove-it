---
id: 05-02-ex2
tier: core
minutes: 8
lesson: 05-02
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Who can view

The share policy grants viewing by two routes, using three rules. Owners can edit (`ownerRule`), anyone who can edit can view (`editRule`), and editors can view (`editorRule`). Prove that a user who is an owner or an editor can view. The case split is supplied: finish the owner case and the editor case, each in its own GAP. The owner case needs two rules, one after the other; the editor case needs one.

The file is `chapters/05-connectives/exercises/02-ex2-who-can-view/ViewRule.lean`. The math variant of this item is `05-02-ex2m`; do either.

Done when: `./prove check 05-02-ex2` prints "goal met: pass".
