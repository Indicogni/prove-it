<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 10-ai1 · Answer

**Verdict: flawed** (`deprecated-name`, revealed by the elaboration error against version 2).

**Evidence.**

- Against version 2 the assistant's proof does not build. The first error is "Unknown identifier
  `totalWait_append_single`": the proof names a lemma that version 2 removed. The second error on
  the same line, "`simp` made no progress", comes from the second change.
- Renaming alone (`simp [totalWait_concat]`, then `omega`) still fails with "`simp` made no
  progress". The goal is `totalWait (first :: (ds ++ [last])) = …`. The outer `totalWait` is
  applied to a list that starts with `first ::`, and the only lemma in the file that rewrites that shape is
  `totalWait_cons`. Version 1 tagged it `@[simp]`, so a plain `simp` used it without being asked;
  version 2 does not, so `simp` never gets past the outer `totalWait`, and `totalWait_concat`
  never sees a term of its shape.
- So the promise "`simp` adapts to library changes" has it backwards. A plain `simp` depends on
  the simp set, which a library update can change without touching your file. When the set
  changes, the proof changes with it: here it broke; elsewhere it may leave a different residue for
  the next tactic, which is the failure lesson 10-05 calls a non-terminal `simp`.

**The repair.** Name what the proof needs:

```lean
  simp only [totalWait_cons, totalWait_concat]
  omega
```

`simp only` rewrites with exactly the two listed lemmas: `totalWait_cons` peels off `first`, and
`totalWait_concat` peels off `last`. What is left is arithmetic with `totalWait ds` as an atom
(`first + (totalWait ds + last) = first + totalWait ds + last`), which `omega` closes. If a future
version renames either lemma again, this proof fails with an unknown identifier on the line that
names it: a loud, local failure instead of a quiet change of residue.

`simp [totalWait_cons]` followed by `omega` also passes today, because `totalWait_concat` is still
tagged `@[simp]` in version 2. It repeats the assistant's mistake in a smaller form: it relies on
a tag that the next version may drop.

**What the repair still does not establish.** The lemma is about `totalWait` as the library
defines it; it says nothing about whether the client really waits for the delays in its schedule.
