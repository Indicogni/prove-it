-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- @readonly
import Std.Tactic.BVDecide
/-!
# Kinds
Probe file for `generated/lean-kinds.json` (AUTHORING §9.3), read by `./prove dev facts`. Each
`-- @kind <name> | <text prefix>` line starts the region that must produce that message kind on
the pin; the engine records the tag of the first message in the region and checks that its text
starts with the prefix. A tag shared by two kinds is replaced by the prefix rule. Nobody types a
kind from memory. The parse error comes last: the parser skips to the next command after it.
-/
namespace Kinds

inductive Rose where
  | node : List Rose → Rose

def pairs : List Nat → Nat
  | [] => 0
  | [_] => 0
  | _ :: _ :: rest => 1 + pairs rest

def wfHalf (n : Nat) : Nat := if n = 0 then 0 else wfHalf (n / 2)
termination_by n
decreasing_by omega

partial def loopUp (n : Nat) : Nat := loopUp (n + 1)

theorem loopA (n : Nat) : n + 0 = 0 + n := by omega
theorem loopB (n : Nat) : 0 + n = n + 0 := by omega

-- @kind try-failed | Tactic `try?` failed
example (p : Prop) : p := by try?

-- @kind exact-search-failed | `exact?` could not close the goal
example (p q : Prop) : p → q := by exact?

-- @kind unsolved-goals | unsolved goals
theorem unsolved (p q : Prop) (hp : p) : p ∧ q := by
  constructor
  exact hp

-- @kind unknown-identifier | Unknown identifier
theorem unknownId : True := foo

-- @kind unknown-constant | Unknown constant
#check @Nat.no_such_lemma_here

-- @kind type-mismatch | Type mismatch
theorem typeMismatch : 2 + 2 = 5 := (rfl : 2 + 2 = 4)

-- @kind app-type-mismatch | Application type mismatch
theorem appMismatch (p q : Prop) (hp : p) : p ∧ q := And.intro hp hp

-- @kind rfl-failed | Tactic `rfl` failed
theorem rflFailed : 2 + 2 = 5 := by rfl

-- @kind decide-failed | Tactic `decide` proved that the proposition
theorem decideFailed : 2 + 2 = 5 := by decide

-- @kind declaration-uses-sorry | declaration uses `sorry`
theorem usesSorry (p : Prop) : p := by sorry

-- @kind unused-variable
theorem unusedVar (p : Prop) (h : p) (h2 : p) : p := h

-- @kind failed-to-synthesize | failed to synthesize
def noInstance : String := toString (fun (n : Nat) => n)

-- @kind omega-failed | omega could not prove the goal
theorem omegaFailed (x y : Nat) : x < y := by omega

-- @kind termination-failed | fail to show termination
def loop (n : Nat) : Nat := loop (n + 1)

-- @kind deprecated
example : ¬ ([] : List Nat) < [] ↔ [] ≤ ([] : List Nat) := List.not_lt_iff_ge

-- @kind no-goals | No goals to be solved
theorem noGoals : True := by
  trivial
  trivial

-- @kind contradiction-failed | Tactic `contradiction` failed
theorem contradictionFailed (p : Prop) (hp : p) : p ∧ True := by
  contradiction

-- @kind anonymous-constructor | Invalid `⟨...⟩` notation
theorem anonymousConstructor (p q : Prop) (h : p ∧ q) : q ∨ p := by
  exact ⟨h.2, h.1⟩

-- @kind function-expected | Function expected
theorem functionExpected (p q : Prop) (h : p ↔ q) (hp : p) : q := by
  exact h hp

-- @kind rcases-failed | Tactic `rcases` failed
theorem rcasesFailed (p q : Prop) (h : p ∨ q) : q ∨ p := by
  obtain ⟨hp, hq⟩ := h
  exact Or.inl hq

-- @kind apply-failed | Tactic `apply` failed
theorem applyFailed (p q : Prop) (hnq : ¬q) : ¬p := by
  apply hnq

-- @kind missing-cases | Missing cases:
def missingCases : Bool → Nat
  | true => 1

-- @kind redundant-alternative | Redundant alternative
def redundantAlternative : Bool → Nat
  | _ => 0
  | true => 1

-- @kind invalid-field | Invalid field
#eval (3 : Nat).triple

-- @kind no-printer | could not synthesize a `
#eval [fun (n : Nat) => n]

-- @kind guard-failed | Expression
#guard 1 + 1 == 3

-- @kind placeholder-unsynthesized | don't know how to synthesize placeholder
example : Nat := _

-- @kind decide-free-variables | Expected type must not contain free variables
example (n : Nat) : n + 0 = n := by decide

-- @kind theorem-not-prop | type of theorem
theorem theoremNotProp : Nat := 3

-- @kind def-prop | Definition
def defProp : 1 = 1 := rfl

-- @kind assumption-failed | Tactic `assumption` failed
example (p q : Prop) (hp : p) : q := by assumption

-- @kind show-failed | `show` tactic failed
example : 1 + 1 = 2 := by
  show 2 = 3
  rfl

-- @kind rewrite-no-occurrence | Tactic `rewrite` failed: Did not find an occurrence of the pattern
example (a b : Nat) (h : a = b) : b + 0 = b := by
  rw [h]

-- @kind rewrite-motive | Tactic `rewrite` failed: motive is not type correct
example (n m : Nat) (h : n = m) (hp : 0 < n) : (⟨0, hp⟩ : Fin n).val = 0 := by
  rw [h]

-- @kind rewrite-invalid-argument | Invalid rewrite argument
example (a : Nat) (ih : Nat) : a = a := by
  rw [ih]

-- @kind rewrite-equations-failed | Failed to rewrite using equation theorems
example (x : Nat) (rest : List Nat) : pairs (x :: rest) = pairs (x :: rest) := by
  rw [pairs]

-- @kind change-failed | 'change' tactic failed
example : 1 + 1 = 2 := by
  change 3 = 2
  rfl

-- @kind calc-invalid-step | invalid 'calc' step
example (a b : Nat) (h : a = b) : a = b :=
  calc a = a := rfl
    _ = a := rfl

-- @kind intro-failed | Tactic `introN` failed
example : (fun x : Nat => x) = (fun x => x) := by
  intro x
  rfl

-- @kind induction-nested | The `induction` tactic does not support the type
example (r : Rose) : True := by
  induction r with
  | node cs ih => trivial

-- @kind invalid-alternative | Invalid alternative name
example (n : Nat) : n + 0 = n := by
  induction n with
  | zero => rfl
  | suc k ih => rfl

-- @kind alternative-missing | Alternative `
example (n : Nat) : n + 0 = n := by
  induction n with
  | succ k ih => rfl

-- @kind clear-failed | Tactic `clear` failed
example (acc : Nat) (h : acc = 0) : True := by
  clear acc
  trivial

-- @kind termination-unproved | failed to prove termination
def badDiv (a b : Nat) : Nat := if b = 0 then a else badDiv (a - b) b
termination_by a

-- @kind decide-stuck | Tactic `decide` failed to reduce
example : wfHalf 4 = 0 := by decide

-- @kind unfold-failed | Tactic `unfold` failed to unfold
example : loopUp 0 = loopUp 0 := by
  unfold loopUp
  rfl

-- @kind not-monotone | Could not prove '
def notMono (n : Nat) : Option Nat := (notMono (n + 1)).map (fun _ => 0) |>.orElse fun _ => if (notMono n).isSome then none else some 0
partial_fixpoint

-- @kind index-unproved | failed to prove index is valid
def badIndex (a : Array Nat) (i : Nat) : Nat := a[i]

-- @kind partial-uninhabited | failed to compile 'partial' definition
partial def emptyLoop (n : Nat) : Empty := emptyLoop n

-- @kind simp-no-progress | `simp` made no progress
example (a b : Nat) (h : a = b) : a = b := by
  simp
  exact h

-- @kind simp-failed | Tactic `simp` failed with a nested error
example (n : Nat) : n + 0 = n := by
  simp only [loopA, loopB]

-- @kind max-recursion | maximum recursion depth has been reached
example : (List.range 5000).length = 5000 := by decide

-- @kind max-heartbeats | (deterministic) timeout
set_option maxHeartbeats 1 in
example : (List.range 50).foldl (· + ·) 0 = 1225 := by simp

-- @kind simp-max-steps | `simp` failed: maximum number of steps exceeded
example (n : Nat) : n + 0 = n := by
  simp (config := { maxSteps := 1 }) only [Nat.add_zero, Nat.zero_add, Nat.add_comm]

-- @kind grind-failed | `grind` failed
example (p q : Prop) (hp : p) : q := by grind

-- @kind cannot-mutate | Variable `
def notMut : Nat := Id.run do
  let x := 0
  x := 1
  return x

-- @kind do-not-monad | invalid `do` notation
def notMonad : Nat := do
  return 1

structure TwoFields where
  x : Nat
  y : Nat

-- @kind fields-missing | Fields missing
def missingField : TwoFields := { x := 1 }

-- @kind alternative-too-many-names | Too many variable names provided at alternative
theorem tooManyNames (p q : Prop) (h : p ∨ q) : q ∨ p := by
  cases h with
  | inl a b => exact Or.inr a
  | inr b => exact Or.inl b

noncomputable def chosen : Nat := Classical.choice ⟨0⟩

-- @kind needs-noncomputable | failed to compile definition, consider marking it as 'noncomputable'
def usesChosen : Nat := chosen + 1

-- @kind bv-counterexample | The prover found a counterexample, consider the following assignment:
theorem bvCounterexample (x y : BitVec 8) : x + y = x := by bv_decide

-- @kind bv-spurious | The prover found a potentially spurious counterexample:
theorem bvSpurious (f : BitVec 8 → BitVec 8) (x : BitVec 8) : f x = x := by bv_decide

-- @kind bv-unsupported | None of the hypotheses are in the supported BitVec fragment
theorem bvUnsupported (n : Nat) (h : n > 0) : n ≥ 1 := by bv_decide

inductive Vec (α : Type) : Nat → Type where
  | nil : Vec α 0
  | cons {n : Nat} : α → Vec α n → Vec α (n + 1)

-- @kind dependent-elimination | Dependent elimination failed
example {n m : Nat} (xs : Vec Nat (n + m)) : True := by
  cases xs
  all_goals trivial

-- @kind induction-index-not-variable | Invalid target: Index in target's type is not a variable
example {n : Nat} (xs : Vec Nat (n + 1)) : True := by
  induction xs
  all_goals trivial

inductive Twig where
  | leaf
  | node : Twig → Twig → Twig

-- @kind recursor-no-code | code generator does not support recursor
def twigSize (t : Twig) : Nat := Twig.rec 1 (fun _ _ a b => a + b + 1) t

-- @kind prop-large-elim
def whichSide (p q : Prop) (h : p ∨ q) : Bool :=
  match h with
  | Or.inl _ => true
  | Or.inr _ => false

def two : Nat := 2

-- @kind not-defeq | Not a definitional equality
theorem notDefeq : two = 3 := rfl

end Kinds

-- @kind unknown-tactic | unknown tactic
theorem unknownTactic : True := by
  frobnicate

-- @kind parse-error | unexpected
theorem parseError : True := by
  exact (
