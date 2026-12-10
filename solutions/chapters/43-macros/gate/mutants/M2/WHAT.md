<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
Puts the notation at level 30, below everything else, so that both sides of it are read in full first.

Fails: below `∧` (35) and below the argument of `¬` (40), `x ∈ᵢ [0, 5) ∧ y ∈ᵢ [0, 5)` and `¬ 12 ∈ᵢ [-3, 12)` no longer group as memberships, and those hidden checks do not elaborate.

lesson: 43-02
