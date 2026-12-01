---
id: 06-03-ex2
tier: core
minutes: 8
lesson: 06-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Someone can view

The share policy, now over users. `editor`, `canEdit` and `canView` are properties of a user. Two rules hold for every user: editors can edit (`editorRule`), and whoever can edit can view (`viewRule`). Some user is an editor (`h`). Show that it is not the case that nobody can view.

1. `intro hall` is supplied. `hall : ∀ u, ¬ canView u` is the assumption you refute, and the goal in the GAP is `False`.
2. Open the box `h` with a line of the shape `obtain ⟨u, hu⟩ := h`. Look at the context: which user do you now know something about?
3. Use the two rules and `hall` at that user. One `exact` line can do it, or a `have` for each step.

The file is `chapters/06-quantifiers/exercises/03-ex2-someone-can-view/SomeoneCanView.lean`. A math variant of the same skill is `06-03-ex2m`; do either.

Done when: `./prove check 06-03-ex2` prints "goal met: pass".
