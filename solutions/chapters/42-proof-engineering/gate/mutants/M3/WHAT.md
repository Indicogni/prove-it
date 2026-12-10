<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
Fixes four proofs and leaves `covered_replay` as `sorry` for a follow-up, since its version-1 proof never broke.

Fails: the `sorry` check; the witness that applies `covered_replay` is not proved either. (The version-1 proof of `covered_replay` passes against both versions once `covered_apply` does.)

lesson: 42-05
