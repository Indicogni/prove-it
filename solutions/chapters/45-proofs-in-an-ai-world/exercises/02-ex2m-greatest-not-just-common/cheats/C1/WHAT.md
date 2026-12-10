<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
Drops "greatest" for a clause the locked numbers happen to meet: `g ∣ a ∧ g ∣ b ∧ (a ∣ g ∨ (2 ∣ g ∧ 3 ∣ g))`. It holds for 12, 18 and 6 and for `n`, `n`, `n`, and fails for 2, 3, 36 and 1. Refused: `holds_scaled` cannot be proved for it (at `n = 1`, 1 is the answer for 2 and 3, and neither 2 nor 6 divides 1), so its proof stays `sorry`.
