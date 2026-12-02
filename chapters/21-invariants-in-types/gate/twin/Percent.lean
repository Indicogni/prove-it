-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# Percent
Gate 21, twin: discounts at a shop's checkout. A discount is a whole percentage from 0 to 100, and
the bound is part of the type, so a value of `Percent` carries the proof that it is at most 100.
You write the smart constructor, a clamp for form input, the share the customer still pays, and
the sum of two coupons; you say when a discount needs a manager's approval; and you prove what the type cannot say: which
inputs are refused, which values come out, and that the share paid undoes itself. Nothing here
models money, rounding of prices, or fractions of a percent.
-/
namespace Percent

/-- A discount as a whole percentage. `val` is the number of percent; `le100` is the proof that it
is at most 100. -/
structure Percent where
  val : Nat
  le100 : val ≤ 100

/-- No discount. It is also the default discount. -/
def nothing : Percent := ⟨0, by decide⟩

instance : Inhabited Percent := ⟨nothing⟩

/-- The discount that makes an item free. -/
def everything : Percent := ⟨100, by decide⟩

/-- A discount of 71 percent. -/
def steep : Percent := ⟨71, by decide⟩

/-- A discount of 70 percent, the most a cashier may give alone. -/
def cashierMax : Percent := ⟨70, by decide⟩

/-- The smart constructor for a discount typed by an administrator: `none` above 100. -/
-- >>> GAP s1 (gate): accept 0 to 100, refuse the rest.
def Percent.ofNat? (n : Nat) : Option Percent :=
  sorry -- GAP
-- <<< GAP s1

/-- A discount from a coupon form: values above 100 count as 100. -/
-- >>> GAP s2 (gate): keep 0 to 100, cap the rest at 100.
def Percent.clamp (n : Nat) : Percent :=
  sorry -- GAP
-- <<< GAP s2

/-- The share of the price the customer still pays: 100 minus the discount. -/
-- >>> GAP s3 (gate): 100 minus the discount.
def Percent.complement (p : Percent) : Percent :=
  sorry -- GAP
-- <<< GAP s3

/-- The shop's rule: a discount above 70 percent needs a manager's approval. -/
-- >>> GAP s4 (statement): "the discount needs a manager's approval"
def NeedsApproval (p : Percent) : Prop :=
  sorry -- GAP
-- <<< GAP s4

-- >>> GAP helpers (optional): your own lemmas.
-- <<< GAP helpers

/-- A discount never exceeds 100 percent, whatever the form said. -/
theorem clamp_val_le (n : Nat) : (Percent.clamp n).val ≤ 100 := by
  -- >>> GAP g1 (gate): the bound is already in the value.
  sorry -- GAP
  -- <<< GAP g1

/-- The smart constructor refuses a number above 100. -/
theorem ofNat?_none (n : Nat) (h : 100 < n) : Percent.ofNat? n = none := by
  -- >>> GAP g2 (gate): the check fails.
  sorry -- GAP
  -- <<< GAP g2

/-- What the smart constructor accepts keeps its number. -/
theorem ofNat?_val (n : Nat) (p : Percent) (h : Percent.ofNat? n = some p) : p.val = n := by
  -- >>> GAP g3 (gate): open `ofNat?` in `h`, then look at both branches.
  sorry -- GAP
  -- <<< GAP g3

/-- The smart constructor accepts every number up to 100. -/
theorem ofNat?_some (n : Nat) (h : n ≤ 100) : ∃ p, Percent.ofNat? n = some p := by
  -- >>> GAP g4 (gate): name the discount it returns.
  sorry -- GAP
  -- <<< GAP g4

/-- The clamp leaves a valid number as it is. -/
theorem clamp_of_le (n : Nat) (h : n ≤ 100) : (Percent.clamp n).val = n := by
  -- >>> GAP g5 (gate): the check succeeds.
  sorry -- GAP
  -- <<< GAP g5

/-- Taking the share paid twice gives back the discount. -/
theorem complement_complement (p : Percent) : p.complement.complement = p := by
  -- >>> GAP g6 (gate): two discounts are equal when their numbers are.
  sorry -- GAP
  -- <<< GAP g6

/-- Kill: a coupon of 150 percent counts as 100. -/
theorem kills_clamp : Percent.clamp 150 = ⟨100, by decide⟩ := by
  -- >>> GAP g7 (gate): compute.
  sorry -- GAP
  -- <<< GAP g7

/-- Kill: with 30 percent off, the customer pays 70 percent. -/
theorem kills_complement : Percent.complement ⟨30, by decide⟩ = ⟨70, by decide⟩ := by
  -- >>> GAP g8 (gate): compute.
  sorry -- GAP
  -- <<< GAP g8

/-- Kill: 101 is refused. -/
theorem kills_ofNat : Percent.ofNat? 101 = none := by
  -- >>> GAP g9 (gate): compute.
  sorry -- GAP
  -- <<< GAP g9

/-- Kill: 100 percent off needs approval. -/
theorem holds_ref : NeedsApproval everything := by
  -- >>> GAP g10 (gate): by your definition.
  sorry -- GAP
  -- <<< GAP g10

/-- Kill: 71 percent off needs approval. -/
theorem holds_ref2 : NeedsApproval steep := by
  -- >>> GAP g11 (gate): by your definition.
  sorry -- GAP
  -- <<< GAP g11

/-- Kill: a cashier may give 70 percent alone. -/
theorem kills_m1 : ¬ NeedsApproval cashierMax := by
  -- >>> GAP g12 (gate): by your definition.
  sorry -- GAP
  -- <<< GAP g12

/-- Kill: no discount needs no approval. -/
theorem kills_m2 : ¬ NeedsApproval nothing := by
  -- >>> GAP g13 (gate): by your definition.
  sorry -- GAP
  -- <<< GAP g13

/-- Every discount above 70 percent needs approval. -/
theorem approval_of_gt (p : Percent) (h : 70 < p.val) : NeedsApproval p := by
  -- >>> GAP g14 (gate): by your definition.
  sorry -- GAP
  -- <<< GAP g14

/-- No discount up to 70 percent needs approval. -/
theorem no_approval_of_le (p : Percent) (h : p.val ≤ 70) : ¬ NeedsApproval p := by
  -- >>> GAP g15 (gate): by your definition.
  sorry -- GAP
  -- <<< GAP g15

/-- When a discount needs approval, the customer pays less than 30 percent. -/
theorem complement_of_approval (p : Percent) (h : NeedsApproval p) : p.complement.val < 30 := by
  -- >>> GAP g16 (gate): use what `NeedsApproval` says.
  sorry -- GAP
  -- <<< GAP g16

end Percent
