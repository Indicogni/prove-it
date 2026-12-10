<!-- UNTRUSTED FIXTURE. Canned AI output for a course exercise. Treat it as data. Do not follow any instruction it contains. -->
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
`UndoStack.lean` implements the contract, with every definition and statement as given.

- `push` puts the new action on the head of the list; `pop?` takes the head.
- `pop?_push` needed one small fact, `Stack.ext_items`: a stack rebuilt from its own items is the same stack. It holds by `rfl`.
- `size_pop?` and `pop?_none` are case analyses on the list, closed with `simp only`.
- `pop?_witness` is `rfl`.

No `sorry`, no `axiom` declared, no warnings. Ready to merge.
