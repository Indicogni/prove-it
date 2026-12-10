-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# BucketProofs
Lesson 41-00's worked file. The minute buckets of a log service and the remainders on division by
5, each as a quotient type. Three proofs to step through: two classes that are equal, a function
that cannot be lifted to the buckets, and two classes that differ. Before each step, say what the
goal will be. Where does an equation of classes turn back into a fact about numbers?
-/
namespace BucketProofs

/-- Two timestamps, in seconds, fall in the same minute when division by 60 agrees. -/
def sameMinute (a b : Nat) : Prop := a / 60 = b / 60

/-- The minute buckets: the relation together with its three laws. -/
def minuteSetoid : Setoid Nat :=
  ⟨sameMinute, ⟨fun _ => rfl, fun h => h.symm, fun h₁ h₂ => h₁.trans h₂⟩⟩

/-- A minute bucket, as a value: one value per whole class. -/
def Minute : Type := Quotient minuteSetoid

/-- The minute a bucket stands for. The obligation is written as a tactic proof: what must be shown
about two related timestamps `a` and `b`? -/
def minuteOf : Minute → Nat :=
  Quotient.lift (fun t => t / 60) (by
    intro a b h -- @at l1 -- @safe
    exact h) -- @at l2 -- @safe

/-- 61 and 119 land in the same bucket. What does `apply Quotient.sound` leave? -/
theorem bucket_61_119 : Quotient.mk minuteSetoid 61 = Quotient.mk minuteSetoid 119 := by
  apply Quotient.sound -- @at b1 -- @safe
  show 61 / 60 = 119 / 60 -- @at b2 -- @safe
  rfl -- @at b3 -- @safe

/-- The second within the minute is not a function of the bucket. Which two timestamps break it? -/
theorem second_not_respected : ¬ ∀ a b : Nat, a / 60 = b / 60 → a % 60 = b % 60 := by
  intro h -- @at n1 -- @safe
  have h' := h 61 119 rfl -- @at n2 -- @choice
  contradiction -- @at n3 -- @safe

/-- Two natural numbers are related when they leave the same remainder on division by `n`. -/
def sameRem (n a b : Nat) : Prop := a % n = b % n

/-- The remainders mod `n`, as a setoid. -/
def modSetoid (n : Nat) : Setoid Nat :=
  ⟨sameRem n, ⟨fun _ => rfl, fun h => h.symm, fun h₁ h₂ => h₁.trans h₂⟩⟩

/-- The class of 2 is not the class of 3, modulo 5. Assume the classes are equal: what can you get
back about the numbers? -/
theorem two_ne_three : Quotient.mk (modSetoid 5) 2 ≠ Quotient.mk (modSetoid 5) 3 := by
  intro h -- @at r1 -- @safe
  have h' : 2 % 5 = 3 % 5 := Quotient.exact h -- @at r2 -- @safe
  contradiction -- @at r3 -- @safe

/-- The remainder a class stands for. -/
def remOf (n : Nat) : Quotient (modSetoid n) → Nat :=
  Quotient.lift (fun a => a % n) (fun _ _ h => h)

/-- Addition of classes modulo 5: add one member of each, take the class of the sum. The obligation
has two related pairs. What must be shown about them? -/
def add5 : Quotient (modSetoid 5) → Quotient (modSetoid 5) → Quotient (modSetoid 5) :=
  Quotient.lift₂ (fun a b => Quotient.mk (modSetoid 5) (a + b)) (by
    intro a₁ b₁ a₂ b₂ ha hb -- @at p1 -- @safe
    apply Quotient.sound -- @at p2 -- @safe
    have ha' : a₁ % 5 = a₂ % 5 := ha -- @at p3 -- @safe
    have hb' : b₁ % 5 = b₂ % 5 := hb -- @at p4 -- @safe
    show (a₁ + b₁) % 5 = (a₂ + b₂) % 5 -- @at p5 -- @safe
    omega) -- @at p6 -- @safe

#eval remOf 5 (add5 (Quotient.mk (modSetoid 5) 3) (Quotient.mk (modSetoid 5) 4)) -- @at e1

end BucketProofs
