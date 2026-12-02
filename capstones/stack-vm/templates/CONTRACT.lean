-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# CONTRACT (template)
Open this file only when parts `vm` and `fold` pass: it supplies `isFolded`, which is part
`fold`'s region `s1`. Opening it earlier marks `fold` "passed with help" (`HINTS.md`).

Your contract for the stack-VM capstone: the pipeline's definitions and statements with `sorry`
in place of every body you hand over and every proof. It is what you would hand to a teammate
or a coding agent: "write `optimize` and `compile`, and make these true". Whoever fills it in may
write any code and any proof, so every property you want must be in a statement.

How to use this template:
1. Copy it next to your other documents, to `my-proofs/capstone-stack-vm/CONTRACT.lean`.
2. Replace the two placeholders `True` (in `optimize_folded` and `optimize_size_le`) with your
   statements, as the theorem names and `capstones/stack-vm/handoff/README.md` step 1 say.
3. Keep every name and every definition as it is. The agent's reply in
   `capstones/stack-vm/impl/agent-handoff/` declares the same names, so that
   `./prove ai-check capstones/stack-vm/impl/agent-handoff/RuleVM.lean --against my-proofs/capstone-stack-vm/CONTRACT.lean`
   can compare the two, statement by statement and definition by definition.
4. Read every statement once more and ask: could someone fill this in with a wrong `optimize` or
   a wrong `compile`, and still prove everything? If yes, the contract needs another statement.
   `MEMO.md` asks you to write down your answer.
5. Check that it elaborates: `./prove axioms <your copy>` lists every declaration; the lines for
   the five theorems show `sorryAx`, and no line shows an axiom outside the standard three.
-/
namespace StackVMContract

/-- The arithmetic a rule can do. There is no division, so no rule can divide by zero. -/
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

/-- A rule. `lit n` is a constant, `var x` reads the field `x` of the request, `bin op a b`
combines two rules, and `cond c a b t e` is "if `a` compares to `b` by `c`, then `t`, else `e`". -/
inductive Expr where
  | lit (n : Int)
  | var (x : String)
  | bin (op : Op) (a b : Expr)
  | cond (c : Cmp) (a b t e : Expr)
  deriving Repr, DecidableEq

/-- The fields of one request, such as `[("cart_total", 4200), ("items", 3)]`. -/
abbrev Env := List (String × Int)

/-- The value of field `x`: the first pair with that name. A field the request does not carry
reads as 0. -/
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

/-- One bytecode instruction. `push n` and `load x` put a value on the stack. `bin op` takes the
top two values and puts back their result. `select c` takes four values, `a`, `b`, `t` and `e`
(`e` on top), and puts back `t` when `a` compares to `b` by `c`, and `e` otherwise. -/
inductive Instr where
  | push (n : Int)
  | load (x : String)
  | bin (op : Op)
  | select (c : Cmp)
  deriving Repr, DecidableEq

/-- The machine's stack. Its first element is the top. -/
abbrev Stack := List Int

/-- Run one instruction: the new stack, or `none` when the stack holds too few values. -/
def step (env : Env) : Instr → Stack → Option Stack
  | Instr.push n, s => some (n :: s)
  | Instr.load x, s => some (lookup env x :: s)
  | Instr.bin op, b :: a :: s => some (op.apply a b :: s)
  | Instr.select c, e :: t :: b :: a :: s => some ((if c.test a b then t else e) :: s)
  | _, _ => none

/-- Run a list of instructions, one after the other, stopping with `none` at the first one that
fails. -/
def exec (env : Env) : List Instr → Stack → Option Stack
  | [], s => some s
  | i :: is, s =>
    match step env i s with
    | some s' => exec env is s'
    | none => none

/-- The size of a rule: the number of its nodes. The compiler emits one instruction per node, so
this is also the length of its compiled code. -/
def size : Expr → Nat
  | Expr.lit _ => 1
  | Expr.var _ => 1
  | Expr.bin _ a b => size a + size b + 1
  | Expr.cond _ a b t e => size a + size b + size t + size e + 1


/-- `true` when no part of the rule is left that the optimizer could still fold: no operation on
two constants and no comparison of two constants, anywhere in the rule. -/
def isFolded (e : Expr) : Bool :=
  match e with
  | Expr.lit _ => true
  | Expr.var _ => true
  | Expr.bin _ (Expr.lit _) (Expr.lit _) => false
  | Expr.bin _ a b => isFolded a && isFolded b
  | Expr.cond _ (Expr.lit _) (Expr.lit _) _ _ => false
  | Expr.cond _ a b t e => isFolded a && isFolded b && isFolded t && isFolded e

/-- The optimizer. The implementer writes the body. -/
def optimize (e : Expr) : Expr := sorry

/-- The compiler. The implementer writes the body. -/
def compile (e : Expr) : List Instr := sorry

/-- The compiled code of a rule, run on any stack, ends with the rule's value on top of that
stack, and nothing else changed. -/
theorem compile_correct (env : Env) (e : Expr) (stk : Stack) :
    exec env (compile e) stk = some (eval env e :: stk) := sorry

/-- Optimizing a rule never changes its value, on any request. -/
theorem optimize_sound (env : Env) (e : Expr) : eval env (optimize e) = eval env e := sorry

/-- The whole pipeline gives the value of the rule as written. -/
theorem pipeline_correct (env : Env) (e : Expr) (stk : Stack) :
    exec env (compile (optimize e)) stk = some (eval env e :: stk) := sorry

/-- Your first statement. Replace `True`. -/
theorem optimize_folded (e : Expr) : True := sorry

/-- Your second statement. Replace `True`. -/
theorem optimize_size_le (e : Expr) : True := sorry

end StackVMContract
