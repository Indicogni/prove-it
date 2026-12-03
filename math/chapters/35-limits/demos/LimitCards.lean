-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Analysis.SpecificLimits.Basic
import Mathlib.Topology.Order.IntermediateValue
import Mathlib.Topology.Order.MonotoneConvergence
/-!
# LimitCards
The `#check` card of every library fact chapter 35 uses (AUTHORING §3.7 rule 6), one section per
lesson, in the order the lessons need them. Mathlib states most of these facts for every type with
the right structure (an ordered field, a metric space), so each card opens with the type and its
instance arguments in square brackets; lesson 30-04 reads them. The chapter uses every fact at
`ℝ`, or at sequences `ℕ → ℝ`. Every output is pinned with `#guard_msgs`, compared with
`whitespace := lax`, because the editor and `./prove` break long lines at different widths.
-/
namespace LimitCards

/-! ## 35-01: the Archimedean property, the absolute value, and moving between ℕ and ℝ -/

/--
info: exists_nat_gt.{u_1} {R : Type u_1} [Semiring R] [PartialOrder R] [IsStrictOrderedRing R]
  [Archimedean R] (x : R) : ∃ n, x < ↑n
-/
#guard_msgs (whitespace := lax) in
#check exists_nat_gt

/--
info: abs_of_pos.{u_1} {α : Type u_1} [Lattice α] [AddGroup α] {a : α} [AddLeftMono α]
  (h : 0 < a) : |a| = a
-/
#guard_msgs (whitespace := lax) in
#check abs_of_pos

/--
info: sub_zero.{u_3} {G : Type u_3} [SubNegZeroMonoid G] (a : G) : a - 0 = a
-/
#guard_msgs (whitespace := lax) in
#check sub_zero

/--
info: one_div_lt.{u_1} {α : Type u_1} [Semifield α] [PartialOrder α] [PosMulReflectLT α]
  {a b : α} (ha : 0 < a) (hb : 0 < b) : 1 / a < b ↔ 1 / b < a
-/
#guard_msgs (whitespace := lax) in
#check one_div_lt

/--
info: div_lt_iff₀.{u_3} {G₀ : Type u_3} [GroupWithZero G₀] [PartialOrder G₀]
  [MulPosReflectLT G₀] {a b c : G₀} (hc : 0 < c) : b / c < a ↔ b < a * c
-/
#guard_msgs (whitespace := lax) in
#check div_lt_iff₀

/--
info: abs_sub_lt_iff.{u_1} {G : Type u_1} [AddCommGroup G] [LinearOrder G]
  [IsOrderedAddMonoid G] {a b c : G} : |a - b| < c ↔ a - b < c ∧ b - a < c
-/
#guard_msgs (whitespace := lax) in
#check abs_sub_lt_iff

/--
info: Nat.cast_le.{u_1} {α : Type u_1} [AddMonoidWithOne α] [PartialOrder α] [AddLeftMono α]
  [ZeroLEOneClass α] [CharZero α] {m n : ℕ} : ↑m ≤ ↑n ↔ m ≤ n
-/
#guard_msgs (whitespace := lax) in
#check Nat.cast_le

/--
info: le_refl.{u_1} {α : Type u_1} [Preorder α] (a : α) : a ≤ a
-/
#guard_msgs (whitespace := lax) in
#check le_refl

/--
info: lt_irrefl.{u_1} {α : Type u_1} [Preorder α] (a : α) : ¬a < a
-/
#guard_msgs (whitespace := lax) in
#check lt_irrefl

/-! ## 35-02: a threshold past two others, half a tolerance, the triangle inequality -/

/--
info: max_le_iff.{u_1} {α : Type u_1} [LinearOrder α] {a b c : α} : max a b ≤ c ↔ a ≤ c ∧ b ≤ c
-/
#guard_msgs (whitespace := lax) in
#check max_le_iff

/--
info: le_max_left.{u_1} {α : Type u_1} [LinearOrder α] (a b : α) : a ≤ max a b
-/
#guard_msgs (whitespace := lax) in
#check le_max_left

/--
info: le_max_right.{u_1} {α : Type u_1} [LinearOrder α] (a b : α) : b ≤ max a b
-/
#guard_msgs (whitespace := lax) in
#check le_max_right

/--
info: half_pos.{u_1} {α : Type u_1} [Semifield α] [PartialOrder α] [PosMulReflectLT α] {a : α}
  [IsStrictOrderedRing α] (h : 0 < a) : 0 < a / 2
-/
#guard_msgs (whitespace := lax) in
#check half_pos

/--
info: add_halves.{u_1} {K : Type u_1} [DivisionSemiring K] [NeZero 2] (a : K)
  : a / 2 + a / 2 = a
-/
#guard_msgs (whitespace := lax) in
#check add_halves

/--
info: abs_add_le.{u_1} {α : Type u_1} [Lattice α] [AddCommGroup α] [AddLeftMono α] (a b : α)
  : |a + b| ≤ |a| + |b|
-/
#guard_msgs (whitespace := lax) in
#check abs_add_le

/--
info: abs_le.{u_1} {G : Type u_1} [AddCommGroup G] [LinearOrder G] [IsOrderedAddMonoid G]
  {a b : G} : |a| ≤ b ↔ -b ≤ a ∧ a ≤ b
-/
#guard_msgs (whitespace := lax) in
#check abs_le

/-- info: sub_self.{u_1} {G : Type u_1} [AddGroup G] (a : G) : a - a = 0 -/
#guard_msgs (whitespace := lax) in
#check sub_self

/--
info: abs_zero.{u_1} {α : Type u_1} [Lattice α] [AddGroup α] [AddLeftMono α] : |0| = 0
-/
#guard_msgs (whitespace := lax) in
#check abs_zero

/--
info: abs_mul.{u_1} {α : Type u_1} [Ring α] [LinearOrder α] [IsOrderedRing α] (a b : α)
  : |a * b| = |a| * |b|
-/
#guard_msgs (whitespace := lax) in
#check abs_mul

/--
info: div_pos.{u_3} {G₀ : Type u_3} [GroupWithZero G₀] [PartialOrder G₀] [PosMulReflectLT G₀]
  {a b : G₀} (ha : 0 < a) (hb : 0 < b) : 0 < a / b
-/
#guard_msgs (whitespace := lax) in
#check div_pos

/-- info: fun c => |c| : ℝ → ℝ -/
#guard_msgs (whitespace := lax) in
#check fun c : ℝ => abs c

/-! ## 35-03: a positive distance, and the triangle inequality through a middle point -/

/--
info: abs_pos.{u_1} {α : Type u_1} [AddGroup α] [LinearOrder α] [AddLeftMono α] {a : α}
  : 0 < |a| ↔ a ≠ 0
-/
#guard_msgs (whitespace := lax) in
#check abs_pos

/--
info: sub_ne_zero.{u_3} {G : Type u_3} [AddGroup G] {a b : G} : a - b ≠ 0 ↔ a ≠ b
-/
#guard_msgs (whitespace := lax) in
#check sub_ne_zero

/--
info: abs_sub_le.{u_1} {G : Type u_1} [AddCommGroup G] [LinearOrder G] [IsOrderedAddMonoid G]
  (a b c : G) : |a - c| ≤ |a - b| + |b - c|
-/
#guard_msgs (whitespace := lax) in
#check abs_sub_le

/--
info: abs_sub_comm.{u_1} {α : Type u_1} [Lattice α] [AddGroup α] (a b : α) : |a - b| = |b - a|
-/
#guard_msgs (whitespace := lax) in
#check abs_sub_comm

/--
info: abs_sub_abs_le_abs_sub.{u_1} {G : Type u_1} [AddCommGroup G] [LinearOrder G]
  [IsOrderedAddMonoid G] (a b : G) : |a| - |b| ≤ |a - b|
-/
#guard_msgs (whitespace := lax) in
#check abs_sub_abs_le_abs_sub

/--
info: abs_nonneg.{u_1} {α : Type u_1} [Lattice α] [AddGroup α] [AddLeftMono α] [AddRightMono α]
  (a : α) : 0 ≤ |a|
-/
#guard_msgs (whitespace := lax) in
#check abs_nonneg

/-! ## 35-04: Mathlib's limits and the lemmas that connect them to ε and N -/

/--
info: Metric.tendsto_atTop.{u, v} {α : Type u} {β : Type v} [PseudoMetricSpace α] [Nonempty β]
  [SemilatticeSup β] {u : β → α} {a : α} : Filter.Tendsto u Filter.atTop (nhds a)
  ↔ ∀ ε > 0, ∃ N, ∀ n ≥ N, dist (u n) a < ε
-/
#guard_msgs (whitespace := lax) in
#check Metric.tendsto_atTop

/--
info: Real.dist_eq (x y : ℝ) : dist x y = |x - y|
-/
#guard_msgs (whitespace := lax) in
#check Real.dist_eq

/--
info: Metric.tendsto_nhds.{u, v} {α : Type u} {β : Type v} [PseudoMetricSpace α] {f : Filter β}
  {u : β → α} {a : α} : Filter.Tendsto u f (nhds a) ↔ ∀ ε > 0, ∀ᶠ (x : β) in f, dist (u x) a < ε
-/
#guard_msgs (whitespace := lax) in
#check Metric.tendsto_nhds

/--
info: Filter.eventually_atTop.{u_3} {α : Type u_3} [Preorder α] [IsDirectedOrder α]
  {p : α → Prop} [Nonempty α] : (∀ᶠ (x : α) in Filter.atTop, p x) ↔ ∃ a, ∀ (b : α), a ≤ b → p b
-/
#guard_msgs (whitespace := lax) in
#check Filter.eventually_atTop

/--
info: tendsto_nhds_unique.{u_1, u_2} {X : Type u_1} {Y : Type u_2} [TopologicalSpace X]
  [T2Space X] {f : Y → X} {l : Filter Y} {a b : X} [l.NeBot] (ha : Filter.Tendsto f l (nhds a))
  (hb : Filter.Tendsto f l (nhds b)) : a = b
-/
#guard_msgs (whitespace := lax) in
#check tendsto_nhds_unique

/--
info: Filter.Tendsto.add.{u_1, u_2} {M : Type u_1} [TopologicalSpace M] [Add M]
  [ContinuousAdd M] {α : Type u_2} {f g : α → M} {x : Filter α} {a b : M}
  (hf : Filter.Tendsto f x (nhds a)) (hg : Filter.Tendsto g x (nhds b)) : Filter.Tendsto
  (fun x => f x + g x) x (nhds (a + b))
-/
#guard_msgs (whitespace := lax) in
#check Filter.Tendsto.add

/--
info: tendsto_one_div_add_atTop_nhds_zero_nat.{u_4} {𝕜 : Type u_4} [DivisionSemiring 𝕜] [CharZero 𝕜]
  [TopologicalSpace 𝕜] [ContinuousSMul ℚ≥0 𝕜] :
  Filter.Tendsto (fun n => 1 / (↑n + 1)) Filter.atTop (nhds 0)
-/
#guard_msgs (whitespace := lax) in
#check tendsto_one_div_add_atTop_nhds_zero_nat

/--
info: tendsto_const_nhds.{u, u_1} {X : Type u} [TopologicalSpace X] {α : Type u_1} {x : X}
  {f : Filter α} : Filter.Tendsto (fun x_1 => x) f (nhds x)
-/
#guard_msgs (whitespace := lax) in
#check tendsto_const_nhds

/--
info: abs_sub.{u_1} {G : Type u_1} [AddCommGroup G] [LinearOrder G] [IsOrderedAddMonoid G]
  (a b : G) : |a - b| ≤ |a| + |b|
-/
#guard_msgs (whitespace := lax) in
#check abs_sub

/-! ### 35-04, limits by composition: the quotient, negation and squeeze laws -/

/--
info: Filter.Tendsto.div.{u_1, u_3} {α : Type u_1} {G₀ : Type u_3} [GroupWithZero G₀]
  [TopologicalSpace G₀] [ContinuousInv₀ G₀] [ContinuousMul G₀] {f g : α → G₀} {l : Filter α}
  {a b : G₀} (hf : Filter.Tendsto f l (nhds a)) (hg : Filter.Tendsto g l (nhds b)) (hy : b ≠ 0)
  : Filter.Tendsto (f / g) l (nhds (a / b))
-/
#guard_msgs (whitespace := lax) in
#check Filter.Tendsto.div

/--
info: tendsto_of_tendsto_of_tendsto_of_le_of_le.{u, v} {α : Type u} {β : Type v}
  [ts : TopologicalSpace α] [Preorder α] [OrderTopology α] {f g h : β → α} {b : Filter β} {a : α}
  (hg : Filter.Tendsto g b (nhds a)) (hh : Filter.Tendsto h b (nhds a)) (hgf : g ≤ f)
  (hfh : f ≤ h) : Filter.Tendsto f b (nhds a)
-/
#guard_msgs (whitespace := lax) in
#check tendsto_of_tendsto_of_tendsto_of_le_of_le

/--
info: Filter.Tendsto.neg.{u_1, u_2} {G : Type u_1} {α : Type u_2} [TopologicalSpace G] [Neg G]
  [ContinuousNeg G] {f : α → G} {l : Filter α} {y : G} (h : Filter.Tendsto f l (nhds y))
  : Filter.Tendsto (fun x => -f x) l (nhds (-y))
-/
#guard_msgs (whitespace := lax) in
#check Filter.Tendsto.neg

/-- info: add_zero.{u_2} {M : Type u_2} [AddZeroClass M] (a : M) : a + 0 = a -/
#guard_msgs (whitespace := lax) in
#check add_zero

/-- info: neg_zero.{u_1} {G : Type u_1} [NegZeroClass G] : -0 = 0 -/
#guard_msgs (whitespace := lax) in
#check neg_zero

/--
info: neg_div.{u_1} {R : Type u_1} [DivisionMonoid R] [HasDistribNeg R] (a b : R) :
  -b / a = -(b / a)
-/
#guard_msgs (whitespace := lax) in
#check neg_div

/--
info: funext.{u, v} {α : Sort u} {β : α → Sort v} {f g : (x : α) → β x}
  (h : ∀ (x : α), f x = g x) : f = g
-/
#guard_msgs (whitespace := lax) in
#check funext

/-! ## 35-05: continuity, and two theorems used as tools -/

/--
info: intermediate_value_Icc.{u, u_1} {α : Type u} [TopologicalSpace α]
  [ConditionallyCompleteLinearOrder α] [OrderTopology α] [DenselyOrdered α] {δ : Type u_1}
  [LinearOrder δ] [TopologicalSpace δ] [OrderClosedTopology δ] {a b : α} (hab : a ≤ b)
  {f : α → δ} (hf : ContinuousOn f (Set.Icc a b)) : Set.Icc (f a) (f b) ⊆ f '' Set.Icc a b
-/
#guard_msgs (whitespace := lax) in
#check intermediate_value_Icc

/--
info: tendsto_atTop_ciSup.{u_1, u_3} {α : Type u_1} {ι : Type u_3} [Preorder ι]
  [TopologicalSpace α] [ConditionallyCompletePartialOrderSup α] [SupConvergenceClass α]
  {f : ι → α} (h_mono : Monotone f) (hbdd : BddAbove (Set.range f))
  : Filter.Tendsto f Filter.atTop (nhds (⨆ i, f i))
-/
#guard_msgs (whitespace := lax) in
#check tendsto_atTop_ciSup

/--
info: Continuous.continuousOn.{u_1, u_2} {α : Type u_1} {β : Type u_2} [TopologicalSpace α]
  [TopologicalSpace β] {f : α → β} {s : Set α} (h : Continuous f) : ContinuousOn f s
-/
#guard_msgs (whitespace := lax) in
#check Continuous.continuousOn

/--
info: continuous_id.{u_1} {X : Type u_1} [TopologicalSpace X] : Continuous id
-/
#guard_msgs (whitespace := lax) in
#check continuous_id

/--
info: Continuous.mul.{u_1, u_2} {M : Type u_1} [TopologicalSpace M] [Mul M] [ContinuousMul M]
  {X : Type u_2} [TopologicalSpace X] {f g : X → M} (hf : Continuous f) (hg : Continuous g)
  : Continuous (f * g)
-/
#guard_msgs (whitespace := lax) in
#check Continuous.mul

/--
info: Metric.continuousAt_iff.{u, v} {α : Type u} {β : Type v} [PseudoMetricSpace α]
  [PseudoMetricSpace β] {f : α → β} {a : α} : ContinuousAt f a ↔ ∀ ε > 0, ∃ δ > 0, ∀
  ⦃x : α⦄, dist x a < δ → dist (f x) (f a) < ε
-/
#guard_msgs (whitespace := lax) in
#check Metric.continuousAt_iff

/--
info: Metric.uniformContinuous_iff.{u, v} {α : Type u} {β : Type v} [PseudoMetricSpace α]
  [PseudoMetricSpace β] {f : α → β} : UniformContinuous f ↔ ∀ ε > 0, ∃ δ > 0, ∀
  ⦃a b : α⦄, dist a b < δ → dist (f a) (f b) < ε
-/
#guard_msgs (whitespace := lax) in
#check Metric.uniformContinuous_iff

/--
info: le_ciSup.{u_1, u_4} {α : Type u_1} {ι : Sort u_4} [ConditionallyCompleteLattice α]
  {f : ι → α} (H : BddAbove (Set.range f)) (c : ι) : f c ≤ iSup f
-/
#guard_msgs (whitespace := lax) in
#check le_ciSup

/--
info: ciSup_le.{u_1, u_4} {α : Type u_1} {ι : Sort u_4} [ConditionallyCompleteLattice α]
  [Nonempty ι] {f : ι → α} {c : α} (H : ∀ (x : ι), f x ≤ c) : iSup f ≤ c
-/
#guard_msgs (whitespace := lax) in
#check ciSup_le

/--
info: isLUB_ciSup.{u_1, u_4} {α : Type u_1} {ι : Sort u_4} [ConditionallyCompleteLattice α]
  [Nonempty ι] {f : ι → α} (H : BddAbove (Set.range f)) : IsLUB (Set.range f) (⨆ i, f i)
-/
#guard_msgs (whitespace := lax) in
#check isLUB_ciSup

/--
info: def IsLUB.{u_1} : {α : Type u_1} → [LE α] → Set α → α → Prop :=
fun {α} [LE α] s => IsLeast (upperBounds s)
-/
#guard_msgs in
#print IsLUB

/-! ### 35-05, added by the lesson: the window, the bars, and reading the tools' hypotheses -/

/--
info: lt_of_lt_of_le.{u_1} {α : Type u_1} [Preorder α] {a b c : α} (hab : a < b) (hbc : b ≤ c)
  : a < c
-/
#guard_msgs (whitespace := lax) in
#check lt_of_lt_of_le

/-- info: min_le_left.{u_1} {α : Type u_1} [LinearOrder α] (a b : α) : min a b ≤ a -/
#guard_msgs (whitespace := lax) in
#check min_le_left

/-- info: min_le_right.{u_1} {α : Type u_1} [LinearOrder α] (a b : α) : min a b ≤ b -/
#guard_msgs (whitespace := lax) in
#check min_le_right

/--
info: abs_lt.{u_1} {α : Type u_1} [AddGroup α] [LinearOrder α] [AddLeftMono α] {a b : α}
  [AddRightMono α] : |a| < b ↔ -b < a ∧ a < b
-/
#guard_msgs (whitespace := lax) in
#check abs_lt

/--
info: div_le_one.{u_1} {α : Type u_1} [Semifield α] [PartialOrder α] [PosMulReflectLT α] {a b : α}
  (hb : 0 < b) : a / b ≤ 1 ↔ a ≤ b
-/
#guard_msgs (whitespace := lax) in
#check div_le_one

/--
info: one_pos.{u_1} {α : Type u_1} [Zero α] [One α] [PartialOrder α] [ZeroLEOneClass α] [NeZero 1]
  : 0 < 1
-/
#guard_msgs (whitespace := lax) in
#check one_pos

/-- info: add_sub_cancel_left.{u_3} {G : Type u_3} [AddCommGroup G] (a b : G) : a + b - a = b -/
#guard_msgs (whitespace := lax) in
#check add_sub_cancel_left

/-- info: sub_sub_cancel_left.{u_3} {G : Type u_3} [AddCommGroup G] (a b : G) : a - b - a = -b -/
#guard_msgs (whitespace := lax) in
#check sub_sub_cancel_left

/-- info: abs_neg.{u_1} {α : Type u_1} [Lattice α] [AddGroup α] (a : α) : |(-a)| = |a| -/
#guard_msgs (whitespace := lax) in
#check abs_neg

/--
info: continuous_const.{u_1, u_2} {X : Type u_1} {Y : Type u_2} [TopologicalSpace X]
  [TopologicalSpace Y] {y : Y} : Continuous fun x => y
-/
#guard_msgs (whitespace := lax) in
#check continuous_const

/--
info: Continuous.sub.{u_1, u_3} {G : Type u_1} {X : Type u_3} [TopologicalSpace X]
  [TopologicalSpace G] [Sub G] [ContinuousSub G] {f g : X → G} (hf : Continuous f)
  (hg : Continuous g) : Continuous (f - g)
-/
#guard_msgs (whitespace := lax) in
#check Continuous.sub

/--
info: Set.mem_Icc.{u_1} {α : Type u_1} [Preorder α] {a b x : α} : x ∈ Set.Icc a b ↔ a ≤ x ∧ x ≤ b
-/
#guard_msgs (whitespace := lax) in
#check Set.mem_Icc

/--
info: Set.mem_image.{u, v} {α : Type u} {β : Type v} (f : α → β) (s : Set α) (y : β)
  : y ∈ f '' s ↔ ∃ x ∈ s, f x = y
-/
#guard_msgs (whitespace := lax) in
#check Set.mem_image

/--
info: Set.mem_range.{u, u_1} {α : Type u} {ι : Sort u_1} {f : ι → α} {x : α}
  : x ∈ Set.range f ↔ ∃ y, f y = x
-/
#guard_msgs (whitespace := lax) in
#check Set.mem_range

/--
info: def Monotone.{u, v} : {α : Type u} → {β : Type v} → [Preorder α] → [Preorder β] → (α → β)
  → Prop := fun {α} {β} [Preorder α] [Preorder β] f => ∀ ⦃a b : α⦄, a ≤ b → f a ≤ f b
-/
#guard_msgs (whitespace := lax) in
#print Monotone

/--
info: def BddAbove.{u_1} : {α : Type u_1} → [LE α] → Set α → Prop :=
  fun {α} [LE α] s => (upperBounds s).Nonempty
-/
#guard_msgs (whitespace := lax) in
#print BddAbove

/--
info: def upperBounds.{u_1} : {α : Type u_1} → [LE α] → Set α → Set α :=
  fun {α} [LE α] s => {x | ∀ ⦃a : α⦄, a ∈ s → a ≤ x}
-/
#guard_msgs (whitespace := lax) in
#print upperBounds

end LimitCards
