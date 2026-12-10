<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
Gives the notation level `max`, like the brackets around it: nothing can then pull its pieces apart, so it cannot be misread.

Fails: at `max` the notation grabs the `1` of `x + 1 ∈ᵢ [1, n + 1)` before `+` does, so a hidden check reads `x + (1 ∈ᵢ [1, n + 1))` and does not elaborate.

lesson: 43-02
