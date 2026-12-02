-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# StackVM
Stack-VM capstone, part `vm`. The checkout service of an online shop prices every cart with small
rules that the business team writes, such as "shipping is 499 cents when the cart total is below
5000 cents, otherwise free". Each rule is an expression. The service simplifies it with constant
folding, compiles it to bytecode, and runs the bytecode on a stack machine for every request.
This file holds the whole pipeline: the rule language and what a rule means (`eval`), the
machine (`exec`), the compiler (`compile`) and the optimizer (`optimize`). You prove that the
compiled code computes what the rule means, on any stack and in front of any code, and that the
optimizer never changes what a rule means. Two wrong compilers show what the statements reject.
-/
namespace StackVM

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

/-- The compiler: code that leaves the rule's value on top of the stack. Both operands are
computed first, the left one first, so the right one ends up on top. -/
def compile : Expr → List Instr
  | Expr.lit n => [Instr.push n]
  | Expr.var x => [Instr.load x]
  | Expr.bin op a b => compile a ++ compile b ++ [Instr.bin op]
  | Expr.cond c a b t e => compile a ++ compile b ++ compile t ++ compile e ++ [Instr.select c]

/-- The optimizer. Constant folding: an operation on two constants becomes its result. Dead-branch
elimination: a comparison of two constants keeps only the branch it picks. It works bottom-up, so
a rule whose parts fold to constants folds too. -/
def optimize : Expr → Expr
  | Expr.lit n => Expr.lit n
  | Expr.var x => Expr.var x
  | Expr.bin op a b =>
    match optimize a, optimize b with
    | Expr.lit x, Expr.lit y => Expr.lit (op.apply x y)
    | a', b' => Expr.bin op a' b'
  | Expr.cond c a b t e =>
    match optimize a, optimize b with
    | Expr.lit x, Expr.lit y => if c.test x y then optimize t else optimize e
    | a', b' => Expr.cond c a' b' (optimize t) (optimize e)

/-- A wrong compiler: it computes the right operand first, so the left one ends up on top. -/
def compileSwapped : Expr → List Instr
  | Expr.lit n => [Instr.push n]
  | Expr.var x => [Instr.load x]
  | Expr.bin op a b => compileSwapped b ++ compileSwapped a ++ [Instr.bin op]
  | Expr.cond c a b t e =>
    compileSwapped a ++ compileSwapped b ++ compileSwapped t ++ compileSwapped e ++ [Instr.select c]

/-- A wrong compiler: it starts every rule with a `push 0` that nothing takes off again, so a
value is left behind under the result. -/
def compileLeaky (e : Expr) : List Instr := Instr.push 0 :: compile e

-- >>> GAP helpers (optional): your own lemmas, if you want them
-- <<< GAP helpers

/-! ## Part 1: the compiler -/

/-- The compiled code of a rule, run in front of any further code on any stack, does what the
further code does on that stack with the rule's value pushed on top. -/
theorem compile_exec (env : Env) (e : Expr) (rest : List Instr) (stk : Stack) :
    exec env (compile e ++ rest) stk = exec env rest (eval env e :: stk) := by
  -- >>> GAP g1 (capstone): induction on `e`, with `rest` and `stk` generalized
  induction e generalizing rest stk with
  | lit n => rfl
  | var x => rfl
  | bin op a b iha ihb =>
    simp only [compile, List.append_assoc, iha, ihb]
    rfl
  | cond c a b t e iha ihb iht ihe =>
    simp only [compile, List.append_assoc, iha, ihb, iht, ihe]
    rfl
  -- <<< GAP g1

/-- The compiled code of a rule, run on any stack, ends with the rule's value on top of that
stack, and nothing else changed. -/
theorem compile_correct (env : Env) (e : Expr) :
    exec env (compile e) [] = some [eval env e] := by
  -- >>> GAP g2 (capstone): `compile_exec` with no further code
  have h := compile_exec env e [] []
  rw [List.append_nil] at h
  rw [h]
  rfl
  -- <<< GAP g2

/-! ## Part 2: the optimizer -/

/-- Optimizing a rule never changes its value, on any request. -/
theorem optimize_sound (env : Env) (e : Expr) : eval env (optimize e) = eval env e := by
  -- >>> GAP g3 (capstone): induction on `e`; in the two cases with a `match`, split on it
  induction e with
  | lit n => rfl
  | var x => rfl
  | bin op a b iha ihb =>
    simp only [optimize]
    split
    · next x y hx hy =>
      simp only [eval, ← iha, ← ihb, hx, hy]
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
  -- <<< GAP g3

/-- The whole pipeline: optimize, compile, run. The result is the value of the rule as written. -/
theorem pipeline_correct (env : Env) (e : Expr) (stk : Stack) :
    exec env (compile (optimize e)) stk = some (eval env e :: stk) := by
  -- >>> GAP g4 (capstone): the two halves, one after the other
  have h := compile_exec env (optimize e) [] stk
  rw [List.append_nil, optimize_sound] at h
  rw [h]
  rfl
  -- <<< GAP g4

/-! ## Part 3: what the compiler statement rejects -/

/-- The statement of `compile_correct` is false for the compiler that swaps the operands. -/
theorem swapped_killed :
    ¬ ∀ (env : Env) (e : Expr) (stk : Stack),
      exec env (compileSwapped e) stk = some (eval env e :: stk) := by
  -- >>> GAP g5 (capstone): one rule, one request and one stack where the swap shows
  intro h
  exact absurd (h [] (Expr.bin Op.sub (Expr.lit 5) (Expr.lit 3)) []) (by decide)
  -- <<< GAP g5

/-- The statement of `compile_correct` is false for the compiler that leaves a value behind. -/
theorem leaky_killed :
    ¬ ∀ (env : Env) (e : Expr) (stk : Stack),
      exec env (compileLeaky e) stk = some (eval env e :: stk) := by
  -- >>> GAP g6 (capstone): one rule, one request and one stack where the extra value shows
  intro h
  exact absurd (h [] (Expr.lit 7) []) (by decide)
  -- <<< GAP g6

end StackVM
