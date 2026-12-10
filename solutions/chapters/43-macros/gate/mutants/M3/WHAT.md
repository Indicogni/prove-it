<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
Stubs `in_range` with `sorry` for now; the theorems that use it build, and the real body can come in the next commit.

Fails: a `sorry` reached through a macro is still `sorryAx`; the axiom check refuses every theorem that uses the tactic.

lesson: 43-05
