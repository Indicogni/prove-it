---
id: 05-06-st
tier: read-state
minutes: 8
lesson: 05-06
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The inverse of a rule

A teammate read the edit rule, `editor → canEdit`, and wrote a theorem: a user who is not an editor cannot edit. Their attempt is `chapters/05-connectives/demos/InverseError.lean`. Read its proof state after the first step, the line `intro hEdit`: open the file and put the cursor at the end of that line, or run

```sh
./prove goals chapters/05-connectives/demos/InverseError.lean
```

and find that step in the list.

1. In `chapters/05-connectives/NOTES.md` (written by `./prove notes 05`), under 05-06, answer: was the goal ever provable? Find one concrete case in which every hypothesis in the state after the first step holds; if you find one, no later step can reach `False`.
2. Prove the two theorems in `NotEditorOfNotEdit.lean`. `inverse_counterexample` is the teammate's statement with concrete truth values: `editor` is `False` and `canEdit` is `True` (an owner who is not an editor). Show that the rule and "not an editor" both hold, and that "cannot edit" fails; each part is a closed formula of `True` and `False`. The last part, `¬¬True`, says that "cannot edit", `¬canEdit`, is false when `canEdit` is `True`. `not_editor_of_not_edit` is what does follow from the rule: the contrapositive.

Repo path: `chapters/05-connectives/exercises/06-st-the-inverse-error/NotEditorOfNotEdit.lean`

Done when: `./prove check 05-06-st` prints "goal met: pass".
