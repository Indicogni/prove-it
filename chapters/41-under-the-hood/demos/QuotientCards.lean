-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# QuotientCards
Lessons 41-00, 41-03 and 41-04: the `#check` cards of the quotient names the chapter uses, each
type pinned on this toolchain. Read each type as a sentence: what goes in, what comes out, and
which argument is a proof obligation. Which axiom does going back from equal classes rest on?
-/
namespace QuotientCards

/--
info: class Setoid.{u} (α : Sort u) : Sort (max 1 u)
number of parameters: 1
fields:
  Setoid.r : α → α → Prop
  Setoid.iseqv : Equivalence Setoid.r
constructor:
  Setoid.mk.{u} {α : Sort u} (r : α → α → Prop) (iseqv : Equivalence r) : Setoid α
-/
#guard_msgs in
#print Setoid

/--
info: @Quotient.mk : {α : Sort u_1} → (s : Setoid α) → α → Quotient s
-/
#guard_msgs in
#check @Quotient.mk
/--
info: @Quotient.sound : ∀ {α : Sort u_1} {s : Setoid α} {a b : α}, a ≈ b → Quotient.mk s a = Quotient.mk s b
-/
#guard_msgs in
#check @Quotient.sound
/--
info: @Quotient.exact : ∀ {α : Sort u_1} {s : Setoid α} {a b : α}, Quotient.mk s a = Quotient.mk s b → a ≈ b
-/
#guard_msgs in
#check @Quotient.exact
/--
info: @Quotient.lift : {α : Sort u_1} →
  {β : Sort u_2} → {s : Setoid α} → (f : α → β) → (∀ (a b : α), a ≈ b → f a = f b) → Quotient s → β
-/
#guard_msgs in
#check @Quotient.lift
/--
info: @Quotient.lift₂ : {α : Sort u_1} →
  {β : Sort u_2} →
    {φ : Sort u_3} →
      {s₁ : Setoid α} →
        {s₂ : Setoid β} →
          (f : α → β → φ) →
            (∀ (a₁ : α) (b₁ : β) (a₂ : α) (b₂ : β), a₁ ≈ a₂ → b₁ ≈ b₂ → f a₁ b₁ = f a₂ b₂) →
              Quotient s₁ → Quotient s₂ → φ
-/
#guard_msgs in
#check @Quotient.lift₂
/--
info: @Quotient.ind : ∀ {α : Sort u_1} {s : Setoid α} {motive : Quotient s → Prop},
  (∀ (a : α), motive (Quotient.mk s a)) → ∀ (q : Quotient s), motive q
-/
#guard_msgs in
#check @Quotient.ind

/-- info: 'Quotient.exact' depends on axioms: [propext] -/
#guard_msgs in
#print axioms Quotient.exact

/--
info: @Quotient.decidableEq : {α : Sort u_1} → {s : Setoid α} → [d : (a b : α) → Decidable (a ≈ b)] → DecidableEq (Quotient s)
-/
#guard_msgs in
#check @Quotient.decidableEq

end QuotientCards
