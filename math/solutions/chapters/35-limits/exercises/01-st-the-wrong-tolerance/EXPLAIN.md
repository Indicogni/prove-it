<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 35-01-st · Model answer

The wrong number entered at `a2`: `obtain ⟨N, hN⟩ := exists_nat_gt ε` gives a threshold above `ε`, but the last goal at `a7` asks for `1 / ε < ↑n + 1`, which needs a threshold above `1 / ε`. Every later step is the worked proof's step, and each one is correct; they carry the weak promise `hN : ε < ↑N` to the end, where `linarith` would need `1 / ε < ↑N`. With `ε = 1/2` and `N = 1` the hypotheses hold, and at `n = 1` the goal reads `2 < 2`, which is false, so no tactic could close it. Changing `ε` to `1 / ε` in the `obtain` line, and `sorry` back to `linarith`, gives the worked proof.
