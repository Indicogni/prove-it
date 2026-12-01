---
id: 08-01-st
tier: read-state
minutes: 6
lesson: 08-01
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Rewrite before opening

A teammate proved `seats n = 4 * n + 2` by induction. Their zero case was accepted. Their step case started with `rw [ih]`, to use the induction hypothesis at once, and Lean refused that line. Their attempt is `chapters/08-induction/demos/RewriteTooEarly.lean`: the message is pinned in the comment above the theorem, the way Lean prints it. You can also see it live: in the step case of your starter, write `rw [ih]` on the `sorry` line and read the Infoview, then undo the line.

1. The message names a pattern that `rw` looked for and did not find. In `ANSWERS.toml`, under `pattern`, write that term as Lean prints it, spaces included.
2. The goal under the message mentions `seats (k + 1)`, not the pattern. Under `open_first`, write the name of the definition the step must open before `rw [ih]` can find it: the definition's name only, not a `rw` line.
3. Prove the step case in `EarlyRewrite.lean`, in the order that works. Delete the `-- GAP` marker.

Repo path: `chapters/08-induction/exercises/01-st-rewrite-before-opening/`

Done when: `./prove check 08-01-st` prints "goal met: pass".
