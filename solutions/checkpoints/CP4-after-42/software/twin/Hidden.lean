-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-! Maintainer notes (not learner text; the shipped `check.toml` holds no answers). CP4 spec item,
  software variant, twin: the same item as the primary for another component, a newsletter's send
  list, built by another implementation: one pass with an accumulator, `addNew`, not the primary's
  `remove` and `dedup`, so the retake's proof is a generalised induction on the accumulator and does
  not carry over from the primary's (master fixer). Part A: `spec` is a mutation item (§5.1 kind 4)
  on the supplied `merge`, decided on `inputs` below against the hand mutants M1–M9 and the
  killable systematic mutants of `merge`. The
  reference contract is three properties: every subscriber of the first list is in the result
  once and once only, the same for the second list, and everyone in the result is on one of the lists.
  Order is outside the contract (the README says so). Part B: VERDICTS.toml against the protected
  copy in this folder; the order of the verdicts differs from the primary's (accept, reject,
  reject), and the flaws are an edited supplied definition (`spec-gaming`) and a weakened
  statement, so the retake asks for a flaw class the primary does not have (master fixer). The
  contract is about `merge`'s length only; the correct package counts with a walk of its own and
  proves no `count` or membership fact about `merge`, so it does not hold Part A's proof.
-/
namespace Mailing.Hidden
open Mailing

/-- The pairs of lists every statement is decided on: both empty; one empty on either side; an
address on both lists; repeats inside one list; address 0 alone and on both lists (a merge that
treats 0 as "no address" is wrong); disjoint lists; addresses that agree modulo 2 ^ 16 (a merge that
compares 16-bit hashes is wrong); one address four times; nine distinct addresses (a merge with a
buffer of eight is wrong); IDs that agree modulo 2 ^ 64 (a merge that stores 64-bit IDs is wrong,
mutant M9, which a contract guarded by a bound on the IDs below 2 ^ 64 lets through: master fixer). -/
def inputs : List (List Nat × List Nat) :=
  [([], []), ([5], []), ([], [5]), ([3, 1], [1, 2]), ([4, 4, 6], [6, 6]), ([0], []), ([0, 7], [0]),
   ([1, 2], [3, 4]), ([65536, 1], [0, 65536]), ([9, 9], [9, 9]),
   ([4, 8, 15, 16, 23], [42, 4, 99, 100, 101, 8]), ([0, 7], [18446744073709551616])]

end Mailing.Hidden
