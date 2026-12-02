-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ProveTheLaw
`deriving BEq` writes `==` and proves nothing about it. The derived `==` on `UserId` compares the
one field with `Nat`'s `==`, so it does agree with `=`. Can you prove the promise yourself, as an
instance, and does the `contains` lemma then apply?
-/
namespace ProveTheLaw

structure UserId where
  n : Nat
  deriving BEq, Repr

/-- The derived `==` on `UserId` is `==` on the field, by definition. -/
theorem UserId.beq_def (a b : UserId) : (a == b) = (a.n == b.n) := rfl

instance : LawfulBEq UserId where
  rfl {a} := by
    rw [UserId.beq_def]
    exact beq_self_eq_true a.n
  eq_of_beq {a b} h := by
    rw [UserId.beq_def] at h
    cases a
    cases b
    simp at h
    rw [h]

/-- info: instLawfulBEqUserId -/
#guard_msgs in
#synth LawfulBEq UserId

def isAllowed (allow : List UserId) (u : UserId) : Bool :=
  allow.contains u

theorem allowed_mem (allow : List UserId) (u : UserId) (h : isAllowed allow u = true) :
    u ∈ allow :=
  List.mem_of_elem_eq_true h

end ProveTheLaw
