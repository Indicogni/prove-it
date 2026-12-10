-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# SettleThreeLaws
Stretch item for lesson 45-05: three questions of the Equational Theories Project's kind. For each
pair, one statement is true: either the first law implies the second in every magma, or some magma
satisfies the first law and not the second. Prove exactly one slot of each pair. Three laws only;
the project settled every pair among thousands.
-/
namespace SettleThreeLaws

/-- The left-projection law: `op x y = x` for all `x` and `y`. -/
def LeftProj (α : Type) (op : α → α → α) : Prop :=
  ∀ x y : α, op x y = x

/-- Commutativity: `op x y = op y x` for all `x` and `y`. -/
def Comm (α : Type) (op : α → α → α) : Prop :=
  ∀ x y : α, op x y = op y x

/-- Idempotence: `op x x = x` for every `x`. -/
def Idem (α : Type) (op : α → α → α) : Prop :=
  ∀ x : α, op x x = x

-- >>> GAP helpers (stretch): magmas or lemmas of your own, if you want them.
-- <<< GAP helpers

/-- Pair 1: does idempotence imply commutativity in every magma? -/
theorem idem_comm : ∀ (α : Type) (op : α → α → α), Idem α op → Comm α op := by
  -- >>> GAP g1 (stretch): prove pair 1, or leave this slot as shipped and refute it below.
  sorry -- GAP
  -- <<< GAP g1

/-- Pair 1, refuted: some magma is idempotent and not commutative. -/
theorem idem_comm_neg : ¬ ∀ (α : Type) (op : α → α → α), Idem α op → Comm α op := by
  -- >>> GAP g2 (stretch): refute pair 1, or leave this slot as shipped and prove it above.
  intro h
  have hcomm := h Bool (fun a _ => a) (by unfold Idem; decide)
  revert hcomm
  unfold Comm
  decide
  -- <<< GAP g2

/-- Pair 2: does the left-projection law imply idempotence in every magma? -/
theorem leftProj_idem : ∀ (α : Type) (op : α → α → α), LeftProj α op → Idem α op := by
  -- >>> GAP g3 (stretch): prove pair 2, or leave this slot as shipped and refute it below.
  intro α op h x
  exact h x x
  -- <<< GAP g3

/-- Pair 2, refuted: some magma meets the left-projection law and is not idempotent. -/
theorem leftProj_idem_neg : ¬ ∀ (α : Type) (op : α → α → α), LeftProj α op → Idem α op := by
  -- >>> GAP g4 (stretch): refute pair 2, or leave this slot as shipped and prove it above.
  sorry -- GAP
  -- <<< GAP g4

/-- Pair 3: does commutativity imply idempotence in every magma? -/
theorem comm_idem : ∀ (α : Type) (op : α → α → α), Comm α op → Idem α op := by
  -- >>> GAP g5 (stretch): prove pair 3, or leave this slot as shipped and refute it below.
  sorry -- GAP
  -- <<< GAP g5

/-- Pair 3, refuted: some magma is commutative and not idempotent. -/
theorem comm_idem_neg : ¬ ∀ (α : Type) (op : α → α → α), Comm α op → Idem α op := by
  -- >>> GAP g6 (stretch): refute pair 3, or leave this slot as shipped and prove it above.
  intro h
  have hidem := h Bool (fun a b => !(a && b)) (by unfold Comm; decide)
  revert hidem
  unfold Idem
  decide
  -- <<< GAP g6

end SettleThreeLaws
