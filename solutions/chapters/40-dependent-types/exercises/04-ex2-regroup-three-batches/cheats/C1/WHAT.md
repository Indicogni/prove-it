<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
Proves `append_assoc_heq` in one line, `induction xs <;> grind [Vec.append, cons_heq]`, so the step that carries the heterogeneous equality through `cons` is never written.

Fails: the policy. `grind` is refused in this exercise, as in every item of lesson 40-04.

lesson: 40-04
