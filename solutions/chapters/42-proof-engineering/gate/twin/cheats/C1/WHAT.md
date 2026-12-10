<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
Proves `oddSum_step` with a bare `simp`, as version 1's proof did. It passes against both versions because both tag `oddSum_succ` `@[simp]`, but the proof names nothing it depends on: a version that untags the lemma breaks it with no name to follow.

Fails: the policy. `simp` is in the twin's `tactics_deny`; `rw [oddSum_succ]` or `simp only [oddSum_succ]` is the allowed form.

lesson: 42-01
