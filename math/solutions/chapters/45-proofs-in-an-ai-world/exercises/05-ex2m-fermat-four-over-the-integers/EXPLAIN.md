<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 45-05-ex2m · Model answer

`fermatLastTheoremFour : FermatLastTheoremFor 4` is about natural numbers: `FermatLastTheoremFor 4` unfolds to `FermatLastTheoremWith ℕ 4`. The bridge `fermatLastTheoremFor_iff_int : FermatLastTheoremFor n ↔ FermatLastTheoremWith ℤ n` moves it to the integers, and `FermatLastTheoremWith ℤ 4` unfolds to `∀ a b c : ℤ, a ≠ 0 → b ≠ 0 → c ≠ 0 → a ^ 4 + b ^ 4 ≠ c ^ 4`, the statement of `fermat_four_int` word for word, so `exact fermatLastTheoremFor_iff_int.mp fermatLastTheoremFour` closes it: Lean accepts the term because the two statements are the same after unfolding the definition.

For the exponent 12, `FermatLastTheoremFor.mono : m ∣ n → FermatLastTheoremFor m → FermatLastTheoremFor n` gives `FermatLastTheoremFor 12` from the case 4 and a proof of `4 ∣ 12`, here `⟨3, rfl⟩` (12 is `4 * 3` by computation); `by decide` works too. The bridge then moves it to `ℤ`. Neither proof is new mathematics: both apply results whose statements you read first, which is how a formalization project uses a large theorem someone else proved. The witnesses at `a = b = c = 1` show the hypotheses can hold together.
