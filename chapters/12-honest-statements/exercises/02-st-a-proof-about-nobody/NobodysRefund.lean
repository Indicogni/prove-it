-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# NobodysRefund
Read-the-state item for lesson 12-02. A teammate's refund rule: a claim under 20 is small, a claim
over 30 needs review, and the refund is twice the claim. They proved that a small claim that needs
review gets no refund. Read the proof state step by step, answer the two questions in
`ANSWERS.toml`, then prove what is really going on.
-/
namespace NobodysRefund

/-- The teammate's theorem, with their proof. -/
theorem small_review_refund (claim refund : Nat) (hSmall : claim < 20) (hReview : 30 < claim)
    (hRefund : refund = 2 * claim) : refund = 0 := by
  have hBig : 20 < claim := by omega -- @at s1
  exfalso -- @at s2
  omega -- @at s3

-- >>> GAP g1 (read-state): two of the three hypotheses contradict each other; prove it from those two.
theorem small_review_clash (claim : Nat) (hSmall : claim < 20) (hReview : 30 < claim) : False := by
  sorry -- GAP
-- <<< GAP g1

end NobodysRefund
