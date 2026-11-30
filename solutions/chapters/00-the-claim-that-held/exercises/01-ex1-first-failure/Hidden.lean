-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace FirstFailure.Hidden

-- The value of the polynomial at your answer is not prime.
-- @lesson 00-01
#guard isPrime (secondPoly firstFailure) == false

-- The value is prime at every smaller input, so your answer is the first failure.
-- @lesson 00-01
#guard (List.range firstFailure).all (fun n => isPrime (secondPoly n))

end FirstFailure.Hidden
