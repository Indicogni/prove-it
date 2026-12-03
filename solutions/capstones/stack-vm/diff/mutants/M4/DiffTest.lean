-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# DiffTest
Stack-VM capstone, part `diff`. Production runs `run`: the same instructions as the list machine
of part `vm`, in an array, the stack in an array that grows at its end, one loop. Part `refine`
proves that `run` does what the list machine does. The next release, `runV2`, is not proved. A
differential test runs two programs that should agree on many generated inputs and reports the
first input where they do not. Here the two sides are a machine and `eval`, the meaning of a rule.
You write the generator, check it against bugs the machine has had, use it to find out where
`runV2` disagrees, and pin the smallest such rule as a theorem. The file is also a program: its
`main` runs the test.
-/
namespace DiffTest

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

/-- The size of a rule: the number of its nodes, which is also the length of its code. -/
def size : Expr → Nat
  | Expr.lit _ => 1
  | Expr.var _ => 1
  | Expr.bin _ a b => size a + size b + 1
  | Expr.cond _ a b t e => size a + size b + size t + size e + 1

/-- The production machine's loop, with its three primitives passed in: what an operation
computes, what a comparison answers, and how a field is read. The stack is an array whose last
element is the top. The answer is the one value left on the stack, or `none` when an instruction
finds too few values or the code leaves more than one. -/
def machineWith (apply : Op → Int → Int → Int) (test : Cmp → Int → Int → Bool)
    (read : Env → String → Int) (env : Env) (code : Array Instr) : Option Int := Id.run do
  let mut stack : Array Int := #[]
  for i in code do
    match i with
    | Instr.push n => stack := stack.push n
    | Instr.load x => stack := stack.push (read env x)
    | Instr.bin op =>
      match stack.back?, stack.pop.back? with
      | some b, some a => stack := stack.pop.pop.push (apply op a b)
      | _, _ => return none
    | Instr.select c =>
      match stack.back?, stack.pop.back?, stack.pop.pop.back?, stack.pop.pop.pop.back? with
      | some e, some t, some b, some a =>
        stack := stack.pop.pop.pop.pop.push (if test c a b then t else e)
      | _, _, _, _ => return none
  if stack.size = 1 then return stack.back? else return none

/-- The production machine: the loop with the language's own primitives. -/
def run (env : Env) (code : Array Instr) : Option Int :=
  machineWith Op.apply Cmp.test lookup env code

/-- The release candidate. It keeps the stack in 64-bit machine integers, `Int64`, as the engine
it replaces did, because they are faster than `Int`. -/
def runV2 (env : Env) (code : Array Instr) : Option Int := Id.run do
  let mut stack : Array Int64 := #[]
  for i in code do
    match i with
    | Instr.push n => stack := stack.push n.toInt64
    | Instr.load x => stack := stack.push (lookup env x).toInt64
    | Instr.bin op =>
      match stack.back?, stack.pop.back? with
      | some b, some a =>
        let r := match op with
          | Op.add => a + b
          | Op.sub => a - b
          | Op.mul => a * b
        stack := stack.pop.pop.push r
      | _, _ => return none
    | Instr.select c =>
      match stack.back?, stack.pop.back?, stack.pop.pop.back?, stack.pop.pop.pop.back? with
      | some e, some t, some b, some a =>
        stack := stack.pop.pop.pop.pop.push (if c.test a.toInt b.toInt then t else e)
      | _, _, _, _ => return none
  if stack.size = 1 then return stack.back?.map Int64.toInt else return none

/-! ## Four bugs the machine has had

Each was found in production and fixed. A differential test worth keeping finds every one of
them again. -/

/-- Bug 1: `bin` took its two operands in the wrong order. -/
def bugOperandOrder : Env → Array Instr → Option Int :=
  machineWith (fun op a b => op.apply b a) Cmp.test lookup

/-- Bug 2: `select` put back the `else` value when the comparison held, and the `then` value
when it did not. -/
def bugBranchSwap : Env → Array Instr → Option Int :=
  machineWith (fun op a b => op.apply a b) (fun c a b => !c.test a b) lookup

/-- Bug 3: `≤` was answered as `<`. -/
def bugStrictLe : Env → Array Instr → Option Int :=
  machineWith Op.apply (fun c a b => if c = Cmp.le then Cmp.lt.test a b else c.test a b) lookup

/-- Bug 4: a field the request does not carry read as -1, the old engine's "missing" marker,
instead of 0. -/
def bugMissingField : Env → Array Instr → Option Int :=
  machineWith Op.apply Cmp.test (fun env x => if env.any (fun p => p.1 = x) then lookup env x else -1)

/-! ## The test harness -/

/-- The next number of a pseudo-random sequence: a linear congruential generator with the
constants of Knuth's MMIX, modulo 2 to the 64. The same seed always gives the same sequence, so
a failing case can be found again. -/
def nextSeed (s : Nat) : Nat :=
  (s * 6364136223846793005 + 1442695040888963407) % 18446744073709551616

/-- A number below `k` taken from seed `s`. It uses the high bits of `s`: the low bits of a
generator like `nextSeed` repeat with a short period (the lowest bit alternates), so `s % k` on
successive seeds is far from random. -/
def pick (s k : Nat) : Nat :=
  (s / 4294967296) % k

/-- One test case passes when the machine gives the rule's value, both on the rule's own code and
on the code of the optimized rule. -/
def agrees (vm : Env → Array Instr → Option Int) (c : Env × Expr) : Bool :=
  vm c.1 (compile c.2).toArray == some (eval c.1 c.2) &&
    vm c.1 (compile (optimize c.2)).toArray == some (eval c.1 c.2)

/-- The differential test: the cases `gen 0`, `gen 1`, …, `gen (n - 1)` all pass. -/
def diffTest (vm : Env → Array Instr → Option Int) (gen : Nat → Env × Expr) (n : Nat) : Bool :=
  (List.range n).all fun s => agrees vm (gen s)

/-- The first of the cases `gen 0`, …, `gen (n - 1)` that fails, if any. -/
def firstFailure (vm : Env → Array Instr → Option Int) (gen : Nat → Env × Expr) (n : Nat) :
    Option (Env × Expr) :=
  ((List.range n).map gen).find? fun c => !agrees vm c

/-- What the program prints: for each machine, how many of the `n` cases passed, and the first
case that failed. -/
def report (gen : Nat → Env × Expr) (n : Nat) : String :=
  let line := fun (name : String) (vm : Env → Array Instr → Option Int) =>
    let passed := ((List.range n).filter fun s => agrees vm (gen s)).length
    let first := match firstFailure vm gen n with
      | some c => "; first failure: " ++ reprStr c
      | none => ""
    name ++ ": " ++ toString passed ++ " of " ++ toString n ++ " cases agree with eval" ++ first
  line "run" run ++ "\n" ++ line "runV2" runV2


/-! ## Your definitions -/

-- >>> GAP s1 (capstone): a rule of depth at most `d`, made from the seed `s` alone
def genExpr (s d : Nat) : Expr :=
  -- a constant: small values that make comparisons tie, and values far beyond 64 bits
  let lit := fun (t : Nat) =>
    match pick t 6 with
    | 0 => (0 : Int)
    | 1 => 1
    | 2 => 2
    | 3 => Int.ofNat (pick t 1000)
    | 4 => -Int.ofNat (pick t 1000)
    | _ => Int.ofNat (t * t)
  -- a field: three that the generated requests carry, and `zone`, which they never do
  let field := fun (t : Nat) =>
    match pick t 4 with
    | 0 => "cart_total"
    | 1 => "items"
    | 2 => "tier"
    | _ => "zone"
  let leaf := fun (t : Nat) =>
    if pick t 2 = 0 then Expr.lit (lit (nextSeed t)) else Expr.var (field (nextSeed t))
  let op := fun (t : Nat) =>
    match pick t 3 with
    | 0 => Op.add
    | 1 => Op.sub
    | _ => Op.mul
  let cmp := fun (t : Nat) =>
    match pick t 3 with
    | 0 => Cmp.lt
    | 1 => Cmp.le
    | _ => Cmp.eq
  match d with
  | 0 => leaf s
  | d' + 1 =>
    let s1 := nextSeed s
    let s2 := nextSeed s1
    let s3 := nextSeed s2
    let s4 := nextSeed s3
    match pick s 5 with
    | 0 => leaf s1
    | 1 => Expr.bin (op s1) (genExpr s2 d') (genExpr s3 d')
    | 2 => Expr.bin (op s1) (genExpr s2 d') (leaf s3)
    | 3 => Expr.cond (cmp s1) (genExpr s1 d') (leaf s2) (genExpr s3 d') (genExpr s4 d')
    | _ => Expr.cond (cmp s1) (leaf s1) (leaf s2) (leaf s3) (leaf s4)
-- <<< GAP s1

-- >>> GAP s2 (capstone): the `s`-th test case, a request and a rule, made from the seed `s` alone
def genCase (s : Nat) : Env × Expr :=
  let s1 := nextSeed (s + 1)
  let s2 := nextSeed s1
  let s3 := nextSeed s2
  let s4 := nextSeed s3
  let value := fun (t : Nat) =>
    match pick t 4 with
    | 0 => (0 : Int)
    | 1 => Int.ofNat (pick t 1000)
    | 2 => -Int.ofNat (pick t 1000)
    | _ => Int.ofNat (t * t)
  ([("cart_total", value s1), ("items", value s2), ("tier", value s3)], genExpr s4 3)
-- <<< GAP s2

-- >>> GAP s3 (capstone): the smallest request and rule you found on which `runV2` and `eval` disagree
def bugCase : Env × Expr :=
  ([("cart_total", 811), ("items", -662), ("tier", 14341745989969716461)],
    Expr.bin Op.mul (Expr.var "tier") (Expr.bin Op.add (Expr.var "items") (Expr.lit 2)))
-- <<< GAP s3

/-! ## The locked theorems -/

/-- On your case, the release candidate does not give the rule's value. -/
theorem v2_disagrees : runV2 bugCase.1 (compile bugCase.2).toArray ≠ some (eval bugCase.1 bugCase.2) := by
  -- >>> GAP g1 (capstone): a closed computation
  decide
  -- <<< GAP g1

/-- On your case, the production machine does: the bug is in the release candidate. -/
theorem run_agrees_on_bug : run bugCase.1 (compile bugCase.2).toArray = some (eval bugCase.1 bugCase.2) := by
  -- >>> GAP g2 (capstone): a closed computation
  decide
  -- <<< GAP g2

end DiffTest

/-- The program: read the number of cases from the first line of standard input (1000 if there
is none), then print the report. -/
def main : IO Unit := do
  let stdin ← IO.getStdin
  let lines ← stdin.lines
  let n := (lines.toList.filterMap String.toNat?).headD 1000
  IO.println (DiffTest.report DiffTest.genCase n)
