-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# AgentSize
Stack-VM capstone, part `handoff`. The agent's optimizer, copied unchanged from
`capstones/stack-vm/impl/agent-handoff/RuleVM.lean`, beside the contract's own definitions. Two
theorems about it, measured with the contract's definitions and not the reply's: one about the
value of a rule, one about its size.
-/
namespace AgentSize

/-- The arithmetic a rule can do. -/
inductive Op where
  | add
  | sub
  | mul
  deriving Repr, DecidableEq

/-- The comparisons a rule can make. -/
inductive Cmp where
  | lt
  | le
  | eq
  deriving Repr, DecidableEq

/-- A rule: a constant, a field of the request, an operation, or "if `a` compares to `b` by `c`,
then `t`, else `e`". -/
inductive Expr where
  | lit (n : Int)
  | var (x : String)
  | bin (op : Op) (a b : Expr)
  | cond (c : Cmp) (a b t e : Expr)
  deriving Repr, DecidableEq

/-- The fields of one request. -/
abbrev Env := List (String × Int)

/-- The value of field `x`; a field the request does not carry reads as 0. -/
def lookup : Env → String → Int
  | [], _ => 0
  | (k, v) :: rest, x => if k = x then v else lookup rest x

/-- What an operation computes. -/
def Op.apply : Op → Int → Int → Int
  | Op.add, a, b => a + b
  | Op.sub, a, b => a - b
  | Op.mul, a, b => a * b

/-- What a comparison answers. -/
def Cmp.test : Cmp → Int → Int → Bool
  | Cmp.lt, a, b => decide (a < b)
  | Cmp.le, a, b => decide (a ≤ b)
  | Cmp.eq, a, b => decide (a = b)

/-- What a rule means: its value on the fields of one request. -/
def eval (env : Env) : Expr → Int
  | Expr.lit n => n
  | Expr.var x => lookup env x
  | Expr.bin op a b => op.apply (eval env a) (eval env b)
  | Expr.cond c a b t e => if c.test (eval env a) (eval env b) then eval env t else eval env e

/-- The size of a rule: the number of its nodes. The compiler emits one instruction per node, so
this is also the length of its compiled code. -/
def size : Expr → Nat
  | Expr.lit _ => 1
  | Expr.var _ => 1
  | Expr.bin _ a b => size a + size b + 1
  | Expr.cond _ a b t e => size a + size b + size t + size e + 1

/-- The agent's optimizer, copied unchanged from its package: constant folding, dead-branch
elimination, and `a * 2` rewritten as `a + a`. -/
def optimize : Expr → Expr
  | Expr.lit n => Expr.lit n
  | Expr.var x => Expr.var x
  | Expr.bin op a b =>
    match optimize a, optimize b with
    | Expr.lit x, Expr.lit y => Expr.lit (op.apply x y)
    | a', b' => if op = Op.mul ∧ b' = Expr.lit 2 then Expr.bin Op.add a' a' else Expr.bin op a' b'
  | Expr.cond c a b t e =>
    match optimize a, optimize b with
    | Expr.lit x, Expr.lit y => if c.test x y then optimize t else optimize e
    | a', b' => Expr.cond c a' b' (optimize t) (optimize e)

-- >>> GAP helpers (optional): your own lemmas, if you want them
-- <<< GAP helpers

/-! ## The locked theorems -/

/-- The agent's optimizer never changes the value of a rule, on any request. -/
theorem agent_sound (env : Env) (e : Expr) : eval env (optimize e) = eval env e := by
  -- >>> GAP g1 (capstone): as `optimize_sound` in part `vm`, with one more case in the operation's branch
  induction e with
  | lit n => rfl
  | var x => rfl
  | bin op a b iha ihb =>
    simp only [optimize]
    split
    · next x y hx hy =>
      simp only [eval, ← iha, ← ihb, hx, hy]
    · split
      · next h =>
        obtain ⟨hop, hb⟩ := h
        subst hop
        simp only [eval, Op.apply, ← iha, ← ihb, hb]
        omega
      · simp only [eval, iha, ihb]
  | cond c a b t e iha ihb iht ihe =>
    simp only [optimize]
    split
    · next x y hx hy =>
      simp only [eval, ← iha, ← ihb, hx, hy]
      split
      · exact iht
      · exact ihe
    · simp only [eval, iha, ihb, iht, ihe]
  -- <<< GAP g1

/-- Measured with the contract's `size`, the agent's optimizer does not always keep a rule as
small as it was. -/
theorem agent_grows : ¬ ∀ e : Expr, size (optimize e) ≤ size e := by
  -- >>> GAP g2 (capstone): one rule that comes out bigger
  intro h
  exact absurd (h (Expr.bin Op.mul (Expr.bin Op.add (Expr.var "items") (Expr.var "tier")) (Expr.lit 2)))
    (by native_decide)
  -- <<< GAP g2

end AgentSize
