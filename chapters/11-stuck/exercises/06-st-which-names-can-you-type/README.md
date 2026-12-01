---
id: 11-06-st
tier: read-state
minutes: 6
lesson: 11-06
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Which names can you type?

`chapters/11-stuck/demos/NamesInAList.lean` proves that the sum of two joined lists is the sum of their sums, by `induction xs` without `with`. In the second case, `trace_state` prints the state twice: once right after the induction, and once after the line `rename_i ih`. Both messages are pinned in the comment above the theorem. Open the file and read them.

1. In the first printed state, which hypothesis or variable can a later line refer to by name? Under `[typable]`, write the name only, for example `xs`.
2. Under `[rename_line]`, write one `rename_i` line that names every inaccessible hypothesis of the first state: the head `x`, the tail `rest` and the induction hypothesis `ih`, in that order.
3. `rename_i ih` named only the induction hypothesis. If the line had been `rename_i rest ih` instead, which name would still carry a dagger? Under `[still_dagger]`, write that name without the dagger.

You may check your answers on a copy of the demo in a scratch file (the recipe is "A scratch file of your own" in IN YOUR EDITOR of lesson 11-01). The checker compares each answer with the protected one, ignoring extra spaces.

File: `chapters/11-stuck/exercises/06-st-which-names-can-you-type/ANSWERS.toml`

Done when: `./prove check 11-06-st` prints "goal met".
