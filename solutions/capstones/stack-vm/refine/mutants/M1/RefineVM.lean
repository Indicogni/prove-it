-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# RefineVM
Stack-VM capstone, part `refine`. Part `vm` proved things about `exec`, the list machine.
Production runs `run`, the array machine of part `diff`: the instructions in an array, the stack
in an array that grows at its end, one loop. Here you prove that `run` does what `exec` does, for
every program: a refinement, as in chapter 25. You write the abstraction function from the array
stack to the list stack, prove the commuting square for one instruction, then for a whole program,
and get the payoff: `run` gives every rule's value. A machine with the operand-order bug of part
`diff` breaks the square at one instruction.
-/
namespace RefineVM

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

/-! ## The production machine -/

/-- The production machine's loop, started on the stack `start`. It is the loop of part `diff`'s
`run`, with the language's own primitives: the stack is an array whose last element is the top,
and the answer is the one value left on it, or `none` when an instruction finds too few values or
the code leaves more than one. -/
def runFrom (env : Env) (code : Array Instr) (start : Array Int) : Option Int := Id.run do
  let mut stack : Array Int := start
  for i in code do
    match i with
    | Instr.push n => stack := stack.push n
    | Instr.load x => stack := stack.push (lookup env x)
    | Instr.bin op =>
      match stack.back?, stack.pop.back? with
      | some b, some a => stack := stack.pop.pop.push (op.apply a b)
      | _, _ => return none
    | Instr.select c =>
      match stack.back?, stack.pop.back?, stack.pop.pop.back?, stack.pop.pop.pop.back? with
      | some e, some t, some b, some a =>
        stack := stack.pop.pop.pop.pop.push (if c.test a b then t else e)
      | _, _, _, _ => return none
  if stack.size = 1 then return stack.back? else return none

/-- The production machine: the loop on an empty stack. -/
def run (env : Env) (code : Array Instr) : Option Int :=
  runFrom env code #[]

/-- One pass of the loop, as a function: the new array stack, or `none` when the stack holds too
few values. -/
def stepA (env : Env) : Instr → Array Int → Option (Array Int)
  | Instr.push n, s => some (s.push n)
  | Instr.load x, s => some (s.push (lookup env x))
  | Instr.bin op, s =>
    match s.back?, s.pop.back? with
    | some b, some a => some (s.pop.pop.push (op.apply a b))
    | _, _ => none
  | Instr.select c, s =>
    match s.back?, s.pop.back?, s.pop.pop.back?, s.pop.pop.pop.back? with
    | some e, some t, some b, some a => some (s.pop.pop.pop.pop.push (if c.test a b then t else e))
    | _, _, _, _ => none

/-- The loop as a recursion over the list of instructions, one pass at a time. -/
def execA (env : Env) : List Instr → Array Int → Option (Array Int)
  | [], s => some s
  | i :: is, s =>
    match stepA env i s with
    | some s' => execA env is s'
    | none => none

/-- What the production machine answers when the loop ends with the stack `s`. -/
def answer (s : Array Int) : Option Int :=
  if s.size = 1 then s.back? else none

/-- What a list stack answers when it holds exactly one value. -/
def single : Stack → Option Int
  | [v] => some v
  | _ => none

/-- The loop and the recursion compute the same thing, from any stack (lesson 20-05: go to the
list, and induct). Supplied, with its proof. -/
theorem runFrom_eq (env : Env) (code : List Instr) (s : Array Int) :
    runFrom env code.toArray s = (execA env code s).bind answer := by
  unfold runFrom
  simp only [Id.run, ← Array.forIn_toList]
  induction code generalizing s with
  | nil =>
    simp [execA, answer]
    split <;> rfl
  | cons i is ih =>
    cases i with
    | push n => simpa [execA, stepA] using ih (s.push n)
    | load x => simpa [execA, stepA] using ih (s.push (lookup env x))
    | bin op =>
      simp only [List.forIn_cons, execA, stepA]
      split
      · simpa using ih _
      · rfl
    | select c =>
      simp only [List.forIn_cons, execA, stepA]
      split
      · simpa using ih _
      · rfl

/-- The production machine is the recursion `execA` on an empty stack, followed by `answer`. -/
theorem run_eq (env : Env) (code : Array Instr) :
    run env code = (execA env code.toList #[]).bind answer := by
  have h := runFrom_eq env code.toList #[]
  rw [Array.toArray_toList] at h
  exact h

/-- A wrong pass, bug 1 of part `diff`: `bin` takes its two operands in the wrong order. -/
def stepSwapped (env : Env) : Instr → Array Int → Option (Array Int)
  | Instr.bin op, s =>
    match s.back?, s.pop.back? with
    | some b, some a => some (s.pop.pop.push (op.apply b a))
    | _, _ => none
  | i, s => stepA env i s

-- >>> GAP s1 (capstone): the list stack that the array stack `a` stands for, top first
def abs (a : Array Int) : Stack :=
  a.toList.reverse
-- <<< GAP s1

-- >>> GAP helpers (optional): your own lemmas, if you want them
theorem abs_push (a : Array Int) (n : Int) : abs (a.push n) = n :: abs a := by
  simp [abs]

theorem abs_cons (a : Array Int) (x : Int) (rest : Stack) (h : abs a = x :: rest) :
    a.back? = some x ∧ abs a.pop = rest := by
  simp only [abs, List.reverse_eq_cons_iff] at h
  simp [abs, ← Array.getLast?_toList, Array.toList_pop, h]

theorem abs_nil (a : Array Int) (h : abs a = []) : a.back? = none := by
  simp only [abs, List.reverse_eq_nil_iff] at h
  simp [← Array.getLast?_toList, h]

theorem abs_length (a : Array Int) : (abs a).length = a.size := by
  simp [abs]

theorem answer_abs (a : Array Int) (stk : Stack) (h : abs a = stk) : answer a = single stk := by
  have hl := abs_length a
  rw [h] at hl
  rcases stk with _ | ⟨v, _ | ⟨x, rest⟩⟩
  · simp at hl
    simp [answer, single, ← hl]
  · simp at hl
    simp [answer, single, ← hl, (abs_cons a v [] h).1]
  · simp at hl
    simp [answer, single, ← hl]

theorem bind_answer (o : Option (Array Int)) : o.bind answer = (o.map abs).bind single := by
  cases o with
  | none => rfl
  | some a => exact answer_abs a (abs a) rfl
-- <<< GAP helpers

/-! ## Part 1: the compiler, again -/

/-- Part `vm`'s compiler theorem, stated again here because the files do not import each other. -/
theorem compile_exec (env : Env) (e : Expr) (rest : List Instr) (stk : Stack) :
    exec env (compile e ++ rest) stk = exec env rest (eval env e :: stk) := by
  -- >>> GAP g1 (capstone): your proof from part `vm`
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

/-- Part `vm`'s corollary, stated again here. -/
theorem compile_correct (env : Env) (e : Expr) (stk : Stack) :
    exec env (compile e) stk = some (eval env e :: stk) := by
  -- >>> GAP g2 (capstone): your proof from part `vm`
  have h := compile_exec env e [] stk
  rw [List.append_nil] at h
  rw [h]
  rfl
  -- <<< GAP g2

/-! ## Part 2: the square -/

/-- The commuting square for one instruction. On every array stack `a`, one pass of the loop and
one step of the list machine, on the list stack `a` stands for, agree: both fail, or both succeed
and the new array stands for the new list. -/
theorem step_square (env : Env) (i : Instr) (a : Array Int) :
    (stepA env i a).map abs = step env i (abs a) := by
  -- >>> GAP g3 (capstone): one case per instruction; in `bin` and `select`, split on `abs a`
  cases i with
  | push n => simp [stepA, step, abs_push]
  | load x => simp [stepA, step, abs_push]
  | bin op =>
    rcases h : abs a with _ | ⟨b, _ | ⟨x, rest⟩⟩
    · simp [stepA, step, abs_nil a h]
    · have h1 := abs_cons a b [] h
      simp [stepA, step, h1.1, abs_nil a.pop h1.2]
    · have h1 := abs_cons a b (x :: rest) h
      have h2 := abs_cons a.pop x rest h1.2
      simp [stepA, step, h1.1, h2.1, abs_push, h2.2]
  | select c =>
    rcases h : abs a with _ | ⟨e, _ | ⟨t, _ | ⟨b, _ | ⟨x, rest⟩⟩⟩⟩
    · simp [stepA, step, abs_nil a h]
    · have h1 := abs_cons a e [] h
      simp [stepA, step, h1.1, abs_nil a.pop h1.2]
    · have h1 := abs_cons a e [t] h
      have h2 := abs_cons a.pop t [] h1.2
      simp [stepA, step, h1.1, h2.1, abs_nil a.pop.pop h2.2]
    · have h1 := abs_cons a e [t, b] h
      have h2 := abs_cons a.pop t [b] h1.2
      have h3 := abs_cons a.pop.pop b [] h2.2
      simp [stepA, step, h1.1, h2.1, h3.1, abs_nil a.pop.pop.pop h3.2]
    · have h1 := abs_cons a e (t :: b :: x :: rest) h
      have h2 := abs_cons a.pop t (b :: x :: rest) h1.2
      have h3 := abs_cons a.pop.pop b (x :: rest) h2.2
      have h4 := abs_cons a.pop.pop.pop x rest h3.2
      simp [stepA, step, h1.1, h2.1, h3.1, h4.1, abs_push, h4.2]
  -- <<< GAP g3

/-- The square for a whole program: the loop, run on any array stack, and the list machine, run
on the list stack it stands for, agree. -/
theorem exec_square (env : Env) (code : List Instr) :
    (execA env code #[]).map abs = exec env code (abs #[]) := by
  -- >>> GAP g4 (capstone): induction on `code`, with `a` generalized; `step_square` in the step
  have gen : ∀ (is : List Instr) (a : Array Int), (execA env is a).map abs = exec env is (abs a) := by
    intro is
    induction is with
    | nil => intro a; rfl
    | cons i is ih =>
      intro a
      have hsq := step_square env i a
      simp only [execA, exec]
      split
      · next a' h =>
        rw [h] at hsq
        rw [← hsq]
        exact ih a'
      · next h =>
        rw [h] at hsq
        rw [← hsq]
        rfl
  exact gen code #[]
  -- <<< GAP g4

/-! ## Part 3: the payoff -/

/-- The production machine refines the list machine: on every program, `run` answers what `exec`
leaves on an empty stack, when it leaves exactly one value. -/
theorem run_refines (env : Env) (code : Array Instr) :
    run env code = (exec env code.toList []).bind single := by
  -- >>> GAP g5 (capstone): `run_eq`, then `exec_square` on the empty array
  have h := exec_square env code.toList
  rw [run_eq]
  have he : abs #[] = [] := rfl
  rw [he] at h
  rw [← h]
  exact bind_answer _
  -- <<< GAP g5

/-- The production machine gives the value of every rule, on every request. -/
theorem run_correct (env : Env) (e : Expr) :
    run env (compile e).toArray = some (eval env e) := by
  -- >>> GAP g6 (capstone): `run_refines`, then `compile_correct`
  rw [run_refines, List.toList_toArray, compile_correct]
  rfl
  -- <<< GAP g6

/-! ## Part 4: what the square rejects -/

/-- The square is false for the pass with the operand-order bug. -/
theorem swapped_breaks_square :
    ¬ ∀ (env : Env) (i : Instr) (a : Array Int),
      (stepSwapped env i a).map abs = step env i (abs a) := by
  -- >>> GAP g7 (capstone): one instruction and one array stack where the swap shows
  intro h
  exact absurd (h [] (Instr.bin Op.sub) #[5, 3]) (by decide)
  -- <<< GAP g7

end RefineVM
