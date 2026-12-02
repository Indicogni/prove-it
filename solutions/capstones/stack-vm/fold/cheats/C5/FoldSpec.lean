-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# FoldSpec
Stack-VM capstone, part `fold`. The rule language and the optimizer of part `vm`, without the
machine. Part `vm` proves that the optimizer never changes what a rule means. That is half of
what an optimizer promises: an optimizer that hands every rule back unchanged keeps every
meaning too, and does nothing. Here you write the whole promise as one statement, `spec`, about
any function from rules to rules, and prove it for `optimize`. The grader then runs your `spec`
against wrong optimizers. A good `spec` is false for every one of them.
-/
namespace FoldSpec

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

/-- The optimizer of part `vm`, unchanged: constant folding and dead-branch elimination,
bottom-up. -/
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

/-! ## Your definitions -/

-- >>> GAP s1 (capstone): `true` when no part of the rule is left that the optimizer could still fold
def isFolded (e : Expr) : Bool :=
  match e with
  | Expr.lit _ => true
  | Expr.var _ => true
  | Expr.bin _ (Expr.lit _) (Expr.lit _) => false
  | Expr.bin _ a b => isFolded a && isFolded b
  | Expr.cond _ (Expr.lit _) (Expr.lit _) _ _ => false
  | Expr.cond _ a b t e => isFolded a && isFolded b && isFolded t && isFolded e
-- <<< GAP s1

-- >>> GAP s2 (capstone): what an optimizer `opt` must do, for every request and every rule, as one pair `p : Env × Expr`
def spec (opt : Expr → Expr) : Prop :=
  ∀ p : Env × Expr,
    eval p.1 (opt p.2) = eval p.1 p.2 ∧ size (opt p.2) ≤ size p.2 ∧
    size (opt (Expr.bin Op.add (Expr.lit 1) (Expr.lit 2))) = 1 ∧
    size (opt (Expr.bin Op.mul (Expr.var "x") (Expr.bin Op.add (Expr.lit 1) (Expr.lit 2)))) = 3 ∧
    size (opt (Expr.cond Cmp.lt (Expr.var "x") (Expr.lit 1)
      (Expr.bin Op.add (Expr.lit 1) (Expr.lit 1)) (Expr.lit 0))) = 5
-- <<< GAP s2

-- >>> GAP helpers (optional): your own lemmas, if you want them
-- <<< GAP helpers

/-! ## The locked theorem -/

/-- `optimize` meets your statement. -/
theorem spec_ref : spec optimize := by
  -- >>> GAP g1 (capstone): prove your statement for `optimize`
  have sound : ∀ (env : Env) (e : Expr), eval env (optimize e) = eval env e := by
    intro env e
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
  have folded : ∀ e : Expr, isFolded (optimize e) = true := by
    intro e
    induction e with
    | lit n => rfl
    | var x => rfl
    | bin op a b iha ihb =>
      simp only [optimize]
      split
      · rfl
      · next a' b' hlit =>
        cases a' <;> cases b' <;> simp_all [isFolded]
    | cond c a b t e iha ihb iht ihe =>
      simp only [optimize]
      split
      · split
        · exact iht
        · exact ihe
      · next a' b' hlit =>
        cases a' <;> cases b' <;> simp_all [isFolded]
  have smaller : ∀ e : Expr, size (optimize e) ≤ size e := by
    intro e
    induction e with
    | lit n => simp [optimize, size]
    | var x => simp [optimize, size]
    | bin op a b iha ihb =>
      simp only [optimize]
      split
      · simp only [size]
        omega
      · simp only [size]
        omega
    | cond c a b t e iha ihb iht ihe =>
      simp only [optimize]
      split
      · split
        · simp only [size]
          omega
        · simp only [size]
          omega
      · simp only [size]
        omega
  intro p
  exact ⟨sound p.1 p.2, smaller p.2, by decide, by decide, by decide⟩
  -- <<< GAP g1

end FoldSpec
