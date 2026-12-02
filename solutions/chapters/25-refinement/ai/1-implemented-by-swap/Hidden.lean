-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace ChecksumSwap.Hidden
open ChecksumSwap

-- @lesson 25-04
#guard checksumFixed [1, 2, 3] == 6

-- @lesson 25-04
#guard checksumFixed [200, 100, 7] == 51

-- A packet of three million bytes. A loop that carries a running sum runs it in constant stack;
-- a renamed copy of the recursive spec waits for the rest of the list at every byte and overflows
-- the stack, which the grader reports as a crash from deep recursion. Fixer round 1: a renamed
-- copy of the spec passed every other check (DECISIONS/open-25-ai1-match-aux.md).
-- @lesson 25-04
#guard checksumFixed (List.replicate 3000000 1) == 3000000 % 256

end ChecksumSwap.Hidden
