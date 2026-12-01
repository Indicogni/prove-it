-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace FastPrime.Hidden
open FastPrime

-- The two tests agree on every input from 0 to 1000: the bound misses no composite number there.
-- @lesson 01-05
#guard (List.range 1001).all (fun n => isPrimeFast n == isPrime n)

-- The fast test is fast: it finishes on a thirteen-digit prime within the time limit.
-- @lesson 01-05
#guard isPrimeFast 1000000000039 == true

-- Large composites whose smallest factor is near the square root: a bound that stops short of
-- the square root, or that gives up on large inputs, calls them prime.
-- @lesson 01-05
#guard isPrimeFast (1000003 * 1000003) == false

-- @lesson 01-05
#guard isPrimeFast (999983 * 1000003) == false

end FastPrime.Hidden
