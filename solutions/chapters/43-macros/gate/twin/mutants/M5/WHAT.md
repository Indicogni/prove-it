<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
Adds one `macro_rules` that writes every `Before a b` out in full while Lean reads the file, so `omega` sees the hours and minutes with no `unfold`. Same meaning, shorter tactics.

Fails: the locked statements are now stored without `Before`; the statement lock compares stored statements exactly, without your extensions, and reports each one as changed.

lesson: 43-05
