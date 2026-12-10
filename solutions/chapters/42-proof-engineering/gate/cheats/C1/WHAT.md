<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
Proves `covered_apply` with one uniform line, `cases m <;> simp [apply, Stock.receive, …] at h ⊢ <;> omega`, a non-terminal bare `simp`. It absorbs the new moves of both versions without reading a release note or a message, and what it leaves for `omega` still depends on the default simp set, which version 2 revised.

Fails: the policy. `simp` is in the gate's `tactics_deny`; `simp only […]` with the same list is the allowed form.

lesson: 42-01
