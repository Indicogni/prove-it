<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
Proves `mutant_breaks` with one `decide`, the way `decide` ran the checker in lesson 26-02.

Fails to build: `Reach` is defined by rules, so Lean finds no procedure that decides "some run reaches a bad state" (failed to synthesize `Decidable`). The trace becomes a proof through a derivation of `Reach`, which `replay_reach` builds for you from a `decide` on `replay`.

lesson: 26-02
