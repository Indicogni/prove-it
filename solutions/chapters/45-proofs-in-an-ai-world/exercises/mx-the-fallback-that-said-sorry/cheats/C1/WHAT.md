<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
Keeps the agent's fallback, written out: `first | (simp …; done) | sorry` in the `cons` case, where `simp` is not given the induction hypothesis. Refused: the proof still contains `sorry`.
