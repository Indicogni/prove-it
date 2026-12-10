<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
Leaves `before` as `sorry` while the rules of `not_before` get finished; the theorems that use it build.

Fails: a `sorry` reached through a macro is still `sorryAx`, and the axiom check refuses every theorem that uses the tactic.

lesson: 43-05
