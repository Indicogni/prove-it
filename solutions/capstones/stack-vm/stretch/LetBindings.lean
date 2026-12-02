-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# LetBindings
Stack-VM capstone, Stretch (optional). The business team asks for names inside a rule:
`let subtotal := items * 150 in if subtotal < 1000 then subtotal else 1000`. A `let` gives a
value a name for the rest of the rule. The machine grows two instructions: `bind x` takes the
value on top of the stack and adds the field `x` to the front of the request's fields, where
`load x` finds it first; `unbind` removes that field again. The machine's state is now the fields
and the stack, and the compiler statement has to say what happens to both.
-/
namespace LetVM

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

/-- A rule, with one more form: `letIn x a b` is "let `x` be the value of `a` in `b`". -/
inductive Expr where
  | lit (n : Int)
  | var (x : String)
  | bin (op : Op) (a b : Expr)
  | cond (c : Cmp) (a b t e : Expr)
  | letIn (x : String) (a b : Expr)
  deriving Repr, DecidableEq

/-- The fields of one request, and the names a rule has bound, newest first. -/
abbrev Env := List (String × Int)

/-- The value of field `x`: the first pair with that name, so the newest binding wins. A field
that is missing reads as 0. -/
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

/-- What a rule means. The body of a `let` is evaluated with the new name in front. -/
def eval (env : Env) : Expr → Int
  | Expr.lit n => n
  | Expr.var x => lookup env x
  | Expr.bin op a b => op.apply (eval env a) (eval env b)
  | Expr.cond c a b t e => if c.test (eval env a) (eval env b) then eval env t else eval env e
  | Expr.letIn x a b => eval ((x, eval env a) :: env) b

/-- The instructions, with `bind x` and `unbind`. -/
inductive Instr where
  | push (n : Int)
  | load (x : String)
  | bin (op : Op)
  | select (c : Cmp)
  | bind (x : String)
  | unbind
  deriving Repr, DecidableEq

/-- The machine's stack. Its first element is the top. -/
abbrev Stack := List Int

/-- Run one instruction on the fields and the stack. -/
def step : Instr → Env × Stack → Option (Env × Stack)
  | Instr.push n, (env, s) => some (env, n :: s)
  | Instr.load x, (env, s) => some (env, lookup env x :: s)
  | Instr.bin op, (env, b :: a :: s) => some (env, op.apply a b :: s)
  | Instr.select c, (env, e :: t :: b :: a :: s) => some (env, (if c.test a b then t else e) :: s)
  | Instr.bind x, (env, v :: s) => some ((x, v) :: env, s)
  | Instr.unbind, (_ :: env, s) => some (env, s)
  | _, _ => none

/-- Run a list of instructions, stopping with `none` at the first one that fails. -/
def exec : List Instr → Env × Stack → Option (Env × Stack)
  | [], st => some st
  | i :: is, st =>
    match step i st with
    | some st' => exec is st'
    | none => none

/-- The compiler. A `let` computes its value, binds it, runs the body, and unbinds. -/
def compile : Expr → List Instr
  | Expr.lit n => [Instr.push n]
  | Expr.var x => [Instr.load x]
  | Expr.bin op a b => compile a ++ compile b ++ [Instr.bin op]
  | Expr.cond c a b t e => compile a ++ compile b ++ compile t ++ compile e ++ [Instr.select c]
  | Expr.letIn x a b => compile a ++ [Instr.bind x] ++ compile b ++ [Instr.unbind]

-- >>> GAP helpers (optional): your own lemmas, if you want them
-- <<< GAP helpers

/-- The compiled code of a rule, run in front of any further code, on any fields and any stack,
does what the further code does on the same fields, with the rule's value pushed on the stack. -/
theorem compile_exec (e : Expr) (rest : List Instr) (env : Env) (stk : Stack) :
    exec (compile e ++ rest) (env, stk) = exec rest (env, eval env e :: stk) := by
  -- >>> GAP g1 (capstone): which variables must the induction generalize now?
  induction e generalizing rest env stk with
  | lit n => rfl
  | var x => rfl
  | bin op a b iha ihb =>
    simp only [compile, List.append_assoc, iha, ihb]
    rfl
  | cond c a b t e iha ihb iht ihe =>
    simp only [compile, List.append_assoc, iha, ihb, iht, ihe]
    rfl
  | letIn x a b iha ihb =>
    simp only [compile, List.append_assoc, iha]
    show exec (compile b ++ ([Instr.unbind] ++ rest)) ((x, eval env a) :: env, stk) = _
    rw [ihb]
    rfl
  -- <<< GAP g1

/-- The compiled code of a rule leaves the fields as they were and the rule's value on top. -/
theorem compile_correct (e : Expr) (env : Env) (stk : Stack) :
    exec (compile e) (env, stk) = some (env, eval env e :: stk) := by
  -- >>> GAP g2 (capstone): `compile_exec` with no further code
  have h := compile_exec e [] env stk
  rw [List.append_nil] at h
  rw [h]
  rfl
  -- <<< GAP g2

end LetVM
