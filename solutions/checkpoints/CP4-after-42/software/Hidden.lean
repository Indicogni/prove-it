-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-! Maintainer notes (not learner text; the shipped `check.toml` holds no answers). CP4 spec item,
  software variant (CURRICULUM §4.8, CP4 row: timed, unseen domain, write a contract, audit three
  fixtures). Part A: `spec` is a mutation item (§5.1 kind 4) on the supplied `dedup`, decided on
  `inputs` below against the hand mutants M1–M9 and the killable systematic mutants of `dedup`.
  The reference contract is two properties: every event of the log is in the result once and once only
  (`count` is 1), and every event of the result is in the log. Order is outside the contract on
  purpose (webhook deliveries carry no order guarantee, the README says so), so a deduplicator that
  keeps the last delivery instead of the first passes, and no hand mutant does that. The two lemmas
  about `remove` (`count_remove`, `mem_of_mem_remove`) are supplied, proved, outside the GAPs (master
  fixer): a reviewer's timed walk put the item at 65 to 75 minutes with them left to find, against
  an estimate of 55; the contract, not a lemma hunt, is the skill the item times. Part B:
  VERDICTS.toml against the protected copy in this folder. Interleaves 12-01 and 12-04 (statements
  that kill mutants), 10-02 (decidable on a concrete log), 08-01 (induction on a list), 12-06 and
  41-05 (audit with evidence), 26-05 or 36-05 (`ai-check --against`), 41-03 (axioms).
-/
namespace Webhooks.Hidden
open Webhooks

/-- The logs every statement is decided on: empty; one event; one event twice; repeats spread out;
event 0 alone and repeated (a receiver that treats 0 as "no id" is wrong); no repeat; event IDs that
agree modulo 2 ^ 16 (a receiver that compares 16-bit IDs is wrong); one event four times; a long log
with nine distinct events (a receiver with a buffer of eight is wrong); IDs that agree modulo 2 ^ 64
(a receiver that stores 64-bit IDs is wrong, mutant M9, and a contract guarded by any bound on the
IDs below 2 ^ 64 lets it through: master fixer, cheat C12). -/
def inputs : List (List Nat) :=
  [[], [5], [5, 5], [3, 1, 3, 2, 1], [0], [0, 0, 7], [1, 2, 3], [65536, 1, 0, 65536], [9, 9, 9, 9],
   [4, 8, 15, 16, 23, 42, 4, 8, 15, 16, 99, 100, 101], [0, 18446744073709551616, 7]]

end Webhooks.Hidden
