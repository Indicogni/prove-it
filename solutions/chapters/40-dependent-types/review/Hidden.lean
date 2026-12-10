-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- Maintainer note (protected). The witness applies the fixed `reverse_correct` to a batch of
-- four; the `#guard` pins `reverse` itself, so a fix that changed `reverse` (it is outside the
-- GAP regions, so the overlay refuses that first) would still be caught here.
namespace VecReverse.Hidden
open VecReverse

-- @lesson 40-01
#guard (Vec.cons 1 (Vec.cons 2 (Vec.cons 3 (Vec.cons 4 Vec.nil)))).reverse.toList == [4, 3, 2, 1]

/-- Witness: `reverse_correct` on a batch of four readings. -/
-- @lesson 40-05
theorem reverse_correct_witness :
    (Vec.cons 1 (Vec.cons 2 (Vec.cons 3 (Vec.cons 4 Vec.nil)))).reverse.toList =
      (Vec.cons 1 (Vec.cons 2 (Vec.cons 3 (Vec.cons 4 Vec.nil)))).toList.reverse :=
  reverse_correct (Vec.cons 1 (Vec.cons 2 (Vec.cons 3 (Vec.cons 4 Vec.nil))))

end VecReverse.Hidden
