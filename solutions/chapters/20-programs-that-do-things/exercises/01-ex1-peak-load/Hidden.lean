-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace PeakLoad.Hidden

-- No samples: the peak is 0.
-- @lesson 20-01
#guard peakLoad #[] == 0

-- The peak sits in the middle of the array.
-- @lesson 20-01
#guard peakLoad #[3, 9, 4] == 9

-- One sample is its own peak.
-- @lesson 20-01
#guard peakLoad #[5] == 5

-- Two equal samples: the peak is that value.
-- @lesson 20-01
#guard peakLoad #[7, 7] == 7

-- The peak appears twice and is followed by a smaller sample.
-- @lesson 20-01
#guard peakLoad #[2, 8, 8, 1] == 8

end PeakLoad.Hidden
