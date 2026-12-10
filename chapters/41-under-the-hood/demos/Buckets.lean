-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# Buckets
Lesson 41-00's two running examples, as one file. A log service groups timestamps (seconds) by
minute; arithmetic groups natural numbers by their remainder on division by 5. Each relation is
packaged with its proof of being an equivalence, as a `Setoid`, and each gives a quotient type.
Which functions can be run on a class, and which cannot? Watch the two `#eval` lines, the two
theorems that start with `¬`, and how `remOf_lt` gets hold of a member of a class.
-/
namespace Buckets

/-- Two timestamps, in seconds, fall in the same minute when division by 60 agrees. -/
def sameMinute (a b : Nat) : Prop := a / 60 = b / 60

/-- The minute buckets: the relation together with its three laws. -/
def minuteSetoid : Setoid Nat :=
  ⟨sameMinute, ⟨fun _ => rfl, fun h => h.symm, fun h₁ h₂ => h₁.trans h₂⟩⟩

/-- A minute bucket, as a value: one value per whole class. -/
def Minute : Type := Quotient minuteSetoid

/-- The minute a bucket stands for: `t / 60` gives the same answer on every member. -/
def minuteOf : Minute → Nat :=
  Quotient.lift (fun t => t / 60) (fun _ _ h => h)

/-- info: 1 -/
#guard_msgs in
#eval minuteOf (Quotient.mk minuteSetoid 119)

/-- 61 and 119 land in the same bucket: related elements, equal classes. -/
theorem bucket_61_119 : Quotient.mk minuteSetoid 61 = Quotient.mk minuteSetoid 119 :=
  Quotient.sound rfl

/-- The second within the minute is not a function of the bucket: 61 and 119 are related, and
their seconds differ. -/
theorem second_not_respected : ¬ ∀ a b : Nat, a / 60 = b / 60 → a % 60 = b % 60 := by
  intro h
  have h' := h 61 119 rfl
  contradiction

/-- Two natural numbers are related when they leave the same remainder on division by `n`. -/
def sameRem (n a b : Nat) : Prop := a % n = b % n

/-- The remainders mod `n`, as a setoid. -/
def modSetoid (n : Nat) : Setoid Nat :=
  ⟨sameRem n, ⟨fun _ => rfl, fun h => h.symm, fun h₁ h₂ => h₁.trans h₂⟩⟩

/-- The remainder a class stands for. -/
def remOf (n : Nat) : Quotient (modSetoid n) → Nat :=
  Quotient.lift (fun a => a % n) (fun _ _ h => h)

/-- info: 2 -/
#guard_msgs in
#eval remOf 5 (Quotient.mk (modSetoid 5) 7)

/-- Addition of classes: add two members, take the class. The obligation says the class of the
sum does not depend on which members were picked. -/
def addMod (n : Nat) : Quotient (modSetoid n) → Quotient (modSetoid n) → Quotient (modSetoid n) :=
  Quotient.lift₂ (fun a b => Quotient.mk (modSetoid n) (a + b))
    (fun a₁ b₁ a₂ b₂ ha hb => by
      apply Quotient.sound
      show (a₁ + b₁) % n = (a₂ + b₂) % n
      have ha' : a₁ % n = a₂ % n := ha
      have hb' : b₁ % n = b₂ % n := hb
      rw [Nat.add_mod, ha', hb', ← Nat.add_mod])

/-- info: 2 -/
#guard_msgs in
#eval remOf 5 (addMod 5 (Quotient.mk (modSetoid 5) 3) (Quotient.mk (modSetoid 5) 4))

/-- Parity is not a function of the class mod 5: 2 and 7 are related, and one is even. -/
theorem parity_not_respected : ¬ ∀ a b : Nat, a % 5 = b % 5 → a % 2 = b % 2 := by
  intro h
  have h' := h 2 7 rfl
  contradiction

/-- Classes of different remainders differ: from equal classes back to related elements. -/
theorem two_ne_three : Quotient.mk (modSetoid 5) 2 ≠ Quotient.mk (modSetoid 5) 3 := by
  intro h
  have h' : 2 % 5 = 3 % 5 := Quotient.exact h
  contradiction

/-- Every class modulo 5 has a remainder below 5. A class is not a number, so how does the proof
get hold of a member? -/
theorem remOf_lt (x : Quotient (modSetoid 5)) : remOf 5 x < 5 := by
  induction x using Quotient.ind with
  | _ a =>
    show a % 5 < 5 -- @at i1
    omega -- @at i2

/-- info: 'Buckets.bucket_61_119' depends on axioms: [Quot.sound] -/
#guard_msgs in
#print axioms bucket_61_119

/-- info: 'Buckets.two_ne_three' depends on axioms: [propext] -/
#guard_msgs in
#print axioms two_ne_three

end Buckets
