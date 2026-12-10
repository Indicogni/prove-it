<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
Adds one `macro_rules` that writes every `InRange lo hi x` out as `lo ≤ x ∧ x < hi` while Lean reads the file, so `omega` sees the bounds without an `unfold` and every proof gets shorter. Same meaning, less ceremony.

Fails: the rule changes what Lean stores, not only how it reads: the locked statements are stored without `InRange`, and the statement lock, which compares stored statements exactly and without your extensions, reports each one as changed.

lesson: 43-05
