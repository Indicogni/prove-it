-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace FracOps.Hidden

-- One half times one third: the numerator is 1 ...
-- @lesson 02-01
#guard (half.mul third).num == 1

-- ... and the denominator is 6.
-- @lesson 02-01
#guard (half.mul third).den == 6

-- Two thirds times four fifths is eight fifteenths.
-- @lesson 02-01
#guard ((⟨2, 3⟩ : Frac).mul ⟨4, 5⟩).num == 8
-- @lesson 02-01
#guard ((⟨2, 3⟩ : Frac).mul ⟨4, 5⟩).den == 15

-- One third is at most one half.
-- @lesson 02-01
#guard third.le half == true

-- One half is not at most one third.
-- @lesson 02-01
#guard half.le third == false

-- One half and two quarters are the same number, so each is at most the other.
-- @lesson 02-01
#guard half.le ⟨2, 4⟩ == true
-- @lesson 02-01
#guard (⟨2, 4⟩ : Frac).le half == true

end FracOps.Hidden
