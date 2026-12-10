<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
Proves `divides_2025` with a hand witness, `⟨675, rfl⟩`, inside a function that ignores its argument `divides3_iff 0`. `names_used` counts the dead argument.

Fails: the policy. `names_used` reads the proof after beta reduction (engine, 2026-12-09), so the dead argument is no use of `divides3_iff`.

lesson: 41-04
