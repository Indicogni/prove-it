<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
Proves `unzip_zip` with `induction xs <;> cases ys <;> grind [Vec.zip, Vec.unzip]`, with no step of its own on the two batches.

Fails: the tactic policy. `grind` is refused in this gate.

lesson: 40-02
