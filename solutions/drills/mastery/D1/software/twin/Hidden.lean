-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-! Maintainer notes (not learner text; the shipped `check.toml` holds no answers). Mastery drill D1,
  software variant, twin (AUTHORING §5.2: an isomorphic item in another domain). The same three
  kinds of item as the primary: `codeSum` from prose, pinned by the `#guard`s below and the locked
  theorems; `spec` graded by mutation of the supplied `checkDigit` on `inputs` against M1 to M8;
  three proofs. The weights are 1 and 3 (EAN-13 and UPC-A), so the swap exception is two digits 5
  apart (3a + b and a + 3b agree modulo 10 exactly when 2(a - b) does), where the primary's is the
  pair 0 and 9. Same reference route: a flag form, induction on `pre` generalizing the flag, two
  finite facts by `decide`, `omega` modulo 10. Policy: the `drills` step of the Mastery software path.
-/
namespace ShelfCodes.Hidden
open ShelfCodes

/-- The bodies every statement is decided on: the empty body (check digit 0, so a check digit of
10 shows there); one digit; the body of the EAN-13 test number 4006381333931 (check digit 1); bodies
whose order matters; odd and even lengths; one whose sum already ends in 0; a body of 13 digits (a
14-digit shipping code), so a statement that says nothing about long bodies is caught by M7. -/
def inputs : List (List Nat) :=
  [[], [0], [5], [9], [1, 2], [2, 1], [4, 5, 6], [3, 9, 3, 3, 3, 1, 8, 3, 6, 0, 0, 4], [9, 9, 9, 9],
   [0, 0, 0, 1], [3, 0, 5], [5, 5], [2, 7, 1, 8, 2, 8, 1, 8, 2, 8, 4, 5, 9]]

-- @lesson 08-01
#guard codeSum [] == 0

-- @lesson 08-01
#guard codeSum [7] == 7

-- @lesson 09-02
#guard codeSum [0, 4] == 12

-- @lesson 09-02
#guard codeSum [2, 9] == 29

-- @lesson 09-02
#guard codeSum [1, 3, 9, 3, 3, 3, 1, 8, 3, 6, 0, 0, 4] == 90

-- @lesson 09-02
#guard codeSum [1, 2, 3, 4, 5, 6] == 1 + 6 + 3 + 12 + 5 + 18

-- @lesson 09-02
#guard valid [1, 3, 9, 3, 3, 3, 1, 8, 3, 6, 0, 0, 4] == true

-- @lesson 09-02
#guard valid [2, 3, 9, 3, 3, 3, 1, 8, 3, 6, 0, 0, 4] == false

/-- Witness: `single_error` applies to the test number with its check digit 1 changed to 2. -/
-- @lesson 12-02
theorem single_error_witness : valid ([] ++ 2 :: [3, 9, 3, 3, 3, 1, 8, 3, 6, 0, 0, 4]) = false :=
  single_error [] [3, 9, 3, 3, 3, 1, 8, 3, 6, 0, 0, 4] 1 2 (by decide) (by decide) (by decide) (by decide)

/-- Witness: `swap_detected` applies to the test number with its 9 and 3 swapped. -/
-- @lesson 12-02
theorem swap_detected_witness : valid ([1, 3] ++ 3 :: 9 :: [3, 3, 1, 8, 3, 6, 0, 0, 4]) = false :=
  swap_detected [1, 3] [3, 3, 1, 8, 3, 6, 0, 0, 4] 9 3 (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide)

end ShelfCodes.Hidden
