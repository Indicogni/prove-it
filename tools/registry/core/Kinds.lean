-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- @readonly
/-!
# Kinds
Probe file for `generated/lean-kinds.json` (AUTHORING §9.3), read by `./prove dev facts`. Each
`-- @kind <name> | <text prefix>` line starts the region that must produce that message kind on
the pin; the engine records the tag of the first message in the region and checks that its text
starts with the prefix. A tag shared by two kinds is replaced by the prefix rule. Nobody types a
kind from memory. The parse error comes last: the parser skips to the next command after it.
-/
namespace Kinds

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

-- @kind no-printer | could not synthesize a `Repr` or `ToString` instance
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

end Kinds

-- @kind parse-error | unexpected
theorem parseError : True := by
  exact (
