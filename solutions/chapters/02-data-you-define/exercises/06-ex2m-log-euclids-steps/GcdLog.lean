-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# GcdLog
Euclid's algorithm that keeps a log: before each step it writes down the pair `(a, b)` it is
about to work on. The log is the state of a `StateM`; no variable changes anywhere. You write
the function; you write no proof.
-/
namespace GcdLog

-- To try your answer, add a line such as
--   #eval (gcdSteps 20 252 105).run []
-- in the playground or in a scratch copy of this file, and read Lean's answer beside it. Delete every
-- line you added outside the GAPs before you run `./prove check`: it refuses edits outside them.
-- The answer is a pair: the gcd, then the log.

/-- Euclid's algorithm with a step budget `fuel`, logging each pair `(a, b)` it visits, in the
order it visits them. With no fuel left it returns `a`; when `b` is `0` it returns `a`;
otherwise it goes on with the pair `(b, a % b)`. The budget makes the recursion structural:
each call has one less step left. -/
def gcdSteps (fuel a b : Nat) : StateM (List (Nat × Nat)) Nat :=
  -- >>> GAP g1 (core): match on fuel; in the step case, log (a, b), then stop or go on with (b, a % b)
  match fuel with
  | 0 => pure a
  | k + 1 => do
    modify (fun log => log ++ [(a, b)])
    if b == 0 then return a else gcdSteps k b (a % b)
  -- <<< GAP g1

end GcdLog
