-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace ParityClaims.Hidden
open ParityClaims

/-- Witness: `even_add_six` applied at `n := 2`, where its hypothesis holds, so the claim is not
true only because `IsEven n` could never be proved. -/
-- @lesson 03-02
theorem even_add_six_witness : IsEven 8 :=
  even_add_six 2 (by trivial)

/-- Witness: `dvd_both` applied to the chain 2 ∣ 4 ∣ 8 ∣ 16, where all three hypotheses hold. -/
-- @lesson 03-04
theorem dvd_both_witness : 2 ∣ 8 ∧ 2 ∣ 16 :=
  dvd_both 2 4 8 16 (by decide) (by decide) (by decide)

/-- Witness: `dvd_four_links` applied to the chain 2 ∣ 4 ∣ 8 ∣ 16 ∣ 32, where all four links hold. -/
-- @lesson 03-04
theorem dvd_four_links_witness : 2 ∣ 32 :=
  dvd_four_links 2 4 8 16 32 (by decide) (by decide) (by decide) (by decide)

/-- The learner's `even_twenty` feeds `even_add_six` twice: the two claims compose. -/
-- @lesson 03-02
theorem even_thirty_two : IsEven 32 :=
  even_add_six 26 (even_add_six 20 even_twenty)

/-- The first half of `dvd_both` is a link from 3 to 12; it feeds a longer chain as its first
link, so the learner's `dvd_both` and `dvd_four_links` compose. -/
-- @lesson 03-04
theorem dvd_both_feeds_chain (h1 : 3 ∣ 6) (h2 : 6 ∣ 12) (h3 : 12 ∣ 24) (h4 : 24 ∣ 48)
    (h5 : 48 ∣ 96) : 3 ∣ 96 :=
  dvd_four_links 3 12 24 48 96 (dvd_both 3 6 12 24 h1 h2 h3).1 h3 h4 h5

/-- The two false claims, in their Bool form, together. -/
-- @lesson 03-01
theorem false_claims : decide (2 ^ 10 = 1000) = false ∧ decide (13 ∣ 1000) = false :=
  ⟨pow_ten_false, thirteen_false⟩

end ParityClaims.Hidden
