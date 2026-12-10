-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-! Maintainer notes (not learner text; the shipped `check.toml` holds no answers). Mastery drill D1,
  software variant (CURRICULUM §4.13; AUTHORING §5.3 item 4), graded like a gate. Three kinds of
  item in one file: `luhnSum` is a definition from prose (§5.1 kind 6), pinned by the `#guard`s
  below and by the locked theorems, which are false for the misreadings the course tried (doubling
  from the left, doubling without subtracting 9, no doubling); `spec` is a decidable statement
  (§5.1 kind 4) graded by mutation of the supplied `checkDigit` on `inputs` against the hand
  mutants M1 to M8; `single_error`, `swap_detected` and `swap_missed` are proofs. The reference
  statement has two halves that kill different mutants: `f body < 10` alone kills M1 (10 for a sum
  that already ends in 0); `valid (f body :: body)` alone kills M2 to M6 but not M1, and M6 (a clamp
  to 9) survives `< 10`. The proofs need the sum of `pre ++ x :: post` split at the changed digit,
  which depends on the parity of `pre.length`: the reference goes through a flag form
  (`luhnFrom`, induction on `pre` generalizing the flag, 08-04), then two finite facts about the
  ten digits proved by `decide` (10-02) and `omega` for the arithmetic modulo 10 (07-05).
  Interleaves 08-04 and 08-05 (generalizing, functional induction), 09-02 (specs for list
  functions), 10-02 (deciders), 12-02 and 12-04 (witnesses, mutants), 42-02 (a lemma API in front
  of a definition). Policy: the `drills` step of the Mastery software path.
-/
namespace CheckDigits.Hidden
open CheckDigits

/-- The bodies every statement is decided on: the empty body (its check digit is 0, so a check
digit that comes out as 10 shows there); one digit, small and large; the body of the standard test
number 7992739871 (check digit 3); bodies whose order matters (a reader from the wrong end gets them
wrong); bodies of odd and even length; one whose sum already ends in 0; a body of 15 digits and one of 19
(the card numbers of 16 and 20 digits), so a statement that says nothing about long bodies is
caught by M7. -/
def inputs : List (List Nat) :=
  [[], [0], [5], [9], [1, 2], [2, 1], [4, 5, 6], [1, 7, 8, 9, 3, 7, 2, 9, 9, 7], [9, 9, 9, 9],
   [0, 0, 0, 1], [3, 0, 5], [5, 5], [1, 2, 3, 4, 5, 6, 7, 8, 9, 0, 4, 5, 3, 9, 4],
   [2, 7, 1, 8, 2, 8, 1, 8, 2, 8, 4, 5, 9, 0, 4, 5, 2, 3, 5]]

-- @lesson 08-01
#guard luhnSum [] == 0

-- @lesson 08-01
#guard luhnSum [7] == 7

-- @lesson 09-02
#guard luhnSum [0, 4] == 8

-- @lesson 09-02
#guard luhnSum [0, 5] == 1

-- @lesson 09-02
#guard luhnSum [0, 7] == 5

-- @lesson 09-02
#guard luhnSum [0, 9] == 9

-- @lesson 09-02
#guard luhnSum [3, 1, 7, 8, 9, 3, 7, 2, 9, 9, 7] == 70

-- @lesson 09-02
#guard luhnSum [1, 2, 3, 4, 5, 6] == 1 + 4 + 3 + 8 + 5 + 3

-- @lesson 09-02
#guard valid [3, 1, 7, 8, 9, 3, 7, 2, 9, 9, 7] == true

-- @lesson 09-02
#guard valid [4, 1, 7, 8, 9, 3, 7, 2, 9, 9, 7] == false

/-- Witness: `single_error` applies to the standard test number with its check digit 3 changed to 4. -/
-- @lesson 12-02
theorem single_error_witness : valid ([] ++ 4 :: [1, 7, 8, 9, 3, 7, 2, 9, 9, 7]) = false :=
  single_error [] [1, 7, 8, 9, 3, 7, 2, 9, 9, 7] 3 4 (by decide) (by decide) (by decide) (by decide)

/-- Witness: `swap_detected` applies to the standard test number with its 8 and 9 swapped. -/
-- @lesson 12-02
theorem swap_detected_witness : valid ([3, 1, 7] ++ 9 :: 8 :: [3, 7, 2, 9, 9, 7]) = false :=
  swap_detected [3, 1, 7] [3, 7, 2, 9, 9, 7] 8 9 (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide)

end CheckDigits.Hidden
