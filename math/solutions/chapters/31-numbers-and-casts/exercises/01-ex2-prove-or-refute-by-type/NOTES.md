<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 31-01-ex2 · maintainer notes

True slots: `mid_le_hi` (`intro lo hi h; unfold mid; omega`), `mid_lt_hi_neg` (`intro h` then `exact absurd (h 3 3 (by decide)) (by decide)`: `mid 3 3` is 3), `half_back_neg` (`intro h` then `exact absurd (h 7) (by decide)`: the left side at 7 is 6). Every claim is a `∀` over ℕ, so `decide` is refused on each slot ("failed to synthesize Decidable"), and the either check cannot be passed by evaluation. Wrong attempts to try in a learner walk: `decide` on `mid_le_hi` (no `Decidable` instance for a `∀` over ℕ), `intro lo hi h; unfold mid; omega` on `mid_lt_hi` (fails: the claim is false at `lo = hi`), and `intro n; omega` on `half_back` (fails: the claim is false at odd `n`).
