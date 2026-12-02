<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
Proves `mutant_disagrees` with one `decide`: `decide` ran the checker in lesson 26-02, so it can run this search too.

Fails to build: `Reach` is defined by rules, so Lean finds no procedure that decides "some run reaches a state that disagrees" (failed to synthesize `Decidable`). The checker's trace becomes a proof through a derivation of `Reach`, which `replay_reach` builds for you from a `decide` on `replay`.

lesson: 26-02
