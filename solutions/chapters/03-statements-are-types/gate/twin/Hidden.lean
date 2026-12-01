-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace ListClaims.Hidden
open ListClaims

/-- Witness: `paired_add_three` applied to a two-item rest, where its hypothesis holds, so the
claim is not true only because `Paired rest` could never be proved. -/
-- @lesson 03-02
theorem paired_add_three_witness :
    Paired ["--host", "db", "--port", "5432", "--user", "app", "--mode", "ro"] :=
  paired_add_three "--host" "db" "--port" "5432" "--user" "app" ["--mode", "ro"] (by trivial)

/-- Witness: `batch_both` applied to batches of 2, pages of 4, 8 records and a quota of 24, where
all three hypotheses hold. -/
-- @lesson 03-04
theorem batch_both_witness :
    2 ∣ (List.replicate 8 0).length ∧ 2 ∣ 24 :=
  batch_both 2 4 24 (List.replicate 8 0) (by decide) (by decide) (by decide)

/-- Witness: `batch_four_links` applied to the chain 2 ∣ 4 ∣ 8 ∣ 16 and 16 records, where all
four links hold. -/
-- @lesson 03-04
theorem batch_four_links_witness : 2 ∣ (List.replicate 16 0).length :=
  batch_four_links 2 4 8 16 (List.replicate 16 0) (by decide) (by decide) (by decide) (by decide)

/-- The learner's `flags_paired` feeds `paired_add_three`: the two claims compose. -/
-- @lesson 03-02
theorem twelve_flags_paired :
    Paired ["-v", "2", "-o", "out", "-n", "4",
      "--host", "db", "--port", "5432", "--user", "app"] :=
  paired_add_three "-v" "2" "-o" "out" "-n" "4" _ flags_paired

/-- The two false claims, in their Bool form, together. -/
-- @lesson 03-01
theorem false_claims :
    decide ([3, 1, 2].reverse = [2, 3, 1]) = false ∧
      decide (([1, 2] ++ [3, 4]).take 3 = [1, 2]) = false :=
  ⟨reverse_false, take_false⟩

end ListClaims.Hidden
