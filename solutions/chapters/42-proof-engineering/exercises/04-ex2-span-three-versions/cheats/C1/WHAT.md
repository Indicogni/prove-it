<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
Proves the merge goals with a bare `simp`: every version tags its merge lemma `@[simp]` under its own name, so `simp` finds it without the proof naming it, and the helpers are skipped.

Fails: the policy. `simp`, `simp_all` and `grind` are in `tactics_deny`; `simp only` stays allowed.

lesson: 42-04
