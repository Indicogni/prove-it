-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace DiffTest.Hidden
open DiffTest

/- The two bugs the file does not list carry neutral names: a failed check prints its expression,
and the expression must not say what the bug is (stack-VM capstone review). -/

/-- A bug the file does not list: `=` was answered as `≤`. -/
def unlistedBug1 : Env → Array Instr → Option Int :=
  machineWith Op.apply (fun c a b => if c = Cmp.eq then Cmp.le.test a b else c.test a b) lookup

/-- A bug the file does not list: arithmetic wrapped around at 32 bits. -/
def unlistedBug2 : Env → Array Instr → Option Int :=
  machineWith (fun op a b => (op.apply a b + 2147483648) % 4294967296 - 2147483648) Cmp.test lookup

/-- The depth of a rule: 0 for a constant or a field, one more than its deepest part otherwise. -/
def depth : Expr → Nat
  | Expr.lit _ => 0
  | Expr.var _ => 0
  | Expr.bin _ a b => max (depth a) (depth b) + 1
  | Expr.cond _ a b t e => max (max (depth a) (depth b)) (max (depth t) (depth e)) + 1

/-- 300 seeds spread over the whole range of `nextSeed`, none of them a seed `genCase` starts
from in the reference: the seeds `genExpr` is run on by itself. -/
def seeds : List Nat := (List.range 300).map fun s => nextSeed (s + 1000)

/-- `genExpr` alone as a generator: its rule at depth 3, on a request that carries no field. -/
def genExprOnly (s : Nat) : Env × Expr := ([], genExpr (nextSeed (s + 1000)) 3)

/-! ### `genCase`, the generator the test runs -/

-- @lesson 25-05
#guard diffTest run genCase 300

-- @lesson 25-05
#guard ((List.range 300).map fun s => (genCase s).2).eraseDups.length ≥ 150

-- @lesson 23-02
#guard !diffTest runV2 genCase 300

-- @lesson 22-01
#guard !diffTest bugOperandOrder genCase 300

-- @lesson 22-01
#guard !diffTest bugBranchSwap genCase 300

-- @lesson 12-03
#guard !diffTest bugStrictLe genCase 300

-- @lesson 12-03
#guard !diffTest bugMissingField genCase 300

-- @lesson 12-03
#guard !diffTest unlistedBug1 genCase 300

-- @lesson 23-02
#guard !diffTest unlistedBug2 genCase 300

/-! ### `genExpr` on its own: its depth bound, its spread, and the bugs a rule alone shows -/

-- @lesson 09-03
#guard seeds.all fun s => (List.range 4).all fun d => depth (genExpr s d) ≤ d

-- @lesson 25-05
#guard (seeds.map fun s => genExpr s 3).eraseDups.length ≥ 150

-- @lesson 25-05
#guard (seeds.filter fun s => depth (genExpr s 3) ≥ 2).length ≥ 75

-- @lesson 25-05
#guard diffTest run genExprOnly 300

-- @lesson 22-01
#guard !diffTest bugOperandOrder genExprOnly 300

-- @lesson 22-01
#guard !diffTest bugBranchSwap genExprOnly 300

-- @lesson 12-03
#guard !diffTest bugStrictLe genExprOnly 300

/-! ### `bugCase` -/

-- @lesson 25-05
#guard size bugCase.2 ≤ 3

end DiffTest.Hidden
