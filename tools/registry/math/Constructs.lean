-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- @readonly
import Mathlib
/-!
# Constructs (math package)
Registry demos for generated/constructs.math.json (AUTHORING 3.7 rule 4). Each `-- @entry <id>`
region shows one construct of the math package's schedule rows on the pinned toolchain and
Mathlib tag; `./prove dev constructs` elaborates this file in the math package and confirms the
entry's syntax kind inside its region, and that each library constant exists.
-/
namespace ConstructsMath

-- @entry nat-notation
example : ℕ := 3

-- @entry int-notation
example : ℤ := -3

-- @entry rat-notation
example : ℚ := 1 / 2

-- @entry real-notation
example : ℝ := 2

-- @entry Nat-math
example : Nat := 3

-- @entry check-math
#check (3 : ℕ)

-- @entry type-star
example (α : Type*) (a : α) : α := a

-- @entry sort-star
example (α : Sort*) (a : α) : α := a

-- @entry variable-math
section
variable {G : Type*} [Group G]
example (a : G) : a * 1 = a := mul_one a
end

-- @entry Group
example (G : Type*) [Group G] (a : G) : a * a⁻¹ = 1 := mul_inv_cancel a

-- @entry eval-math
#eval (2 : ℕ) + 2

-- @entry Set
example : Set ℕ := {n | n < 3}

-- @entry set-builder
example : (2 : ℕ) ∈ {n : ℕ | n < 3} := by decide

-- @entry mem-math
example (s : Set ℕ) (h : 2 ∈ s) : 2 ∈ s := h

-- @entry subset
example (s : Set ℕ) : s ⊆ s := fun _ h => h

-- @entry noncomputable
noncomputable def pick (h : ∃ n : ℕ, 3 < n) : ℕ := Classical.choose h

-- @entry Classical.choose
example (h : ∃ n : ℕ, 3 < n) : 3 < Classical.choose h := Classical.choose_spec h

-- @entry Setoid
example : Setoid ℕ := ⟨fun a b => a % 2 = b % 2, ⟨fun _ => rfl, fun h => h.symm, fun h k => h.trans k⟩⟩

-- @entry Quotient
example (s : Setoid ℕ) : Quotient s := Quotient.mk s 0

-- @entry ZMod
example : (3 : ZMod 4) + 1 = 0 := by decide

-- @entry Finset
example : Finset ℕ := {1, 2, 3}

-- @entry Finset.card
example : ({1, 2, 3} : Finset ℕ).card = 3 := by decide

-- @entry big-sum
example : ∑ i ∈ Finset.range 4, i = 6 := by decide

-- @entry big-prod
example : ∏ i ∈ Finset.range 3, (i + 1) = 6 := by decide

-- @entry Filter.Tendsto
example : Filter.Tendsto (fun n : ℕ => n) Filter.atTop Filter.atTop := Filter.tendsto_id

-- @entry Filter.atTop
example : Filter ℕ := Filter.atTop

-- @entry nhds
example : Filter ℝ := nhds 0

-- @entry eventually
example : ∀ᶠ n in Filter.atTop, (3 : ℕ) ≤ n := Filter.eventually_ge_atTop 3

-- @entry pow-math
example (x : ℝ) : x ^ 2 = x * x := sq x

-- @entry mul_comm
#check @mul_comm

-- @entry mul_pos
#check @mul_pos

-- @entry sq_nonneg
#check @sq_nonneg

-- @entry lt_of_le_of_lt
#check @lt_of_le_of_lt

-- @entry le_of_lt
#check @le_of_lt

-- @entry sub_nonneg
#check @sub_nonneg

-- @entry max_le
#check @max_le

-- @entry max_le_iff
#check @max_le_iff

-- @entry add_le_add_left
#check @add_le_add_left

-- @entry add_le_add_right
#check @add_le_add_right

-- @entry le_refl
#check @le_refl

-- @entry le_trans
#check @le_trans

-- @entry Nat.cast_add
#check @Nat.cast_add

-- @entry Nat.cast_mul
#check @Nat.cast_mul

-- @entry Nat.cast_sub
#check @Nat.cast_sub

-- @entry Nat.cast_div
#check @Nat.cast_div

-- @entry Nat.cast_inj
#check @Nat.cast_inj

-- @entry Nat.cast_le-math
#check @Nat.cast_le

-- @entry Nat.cast_lt
#check @Nat.cast_lt

-- @entry Int.cast_natCast
#check @Int.cast_natCast

-- @entry div_zero
#check @div_zero

-- @entry div_self
#check @div_self

-- @entry div_mul_cancel₀
#check @div_mul_cancel₀

-- @entry add_div
#check @add_div

-- @entry sub_ne_zero
#check @sub_ne_zero

-- @entry mul_le_mul_of_nonneg_right
#check @mul_le_mul_of_nonneg_right

-- @entry pow_le_pow_left₀
#check @pow_le_pow_left₀

-- @entry div_le_div_iff₀
#check @div_le_div_iff₀

-- @entry not-mem-math
example (s : Set ℕ) (h : ¬ (2 ∈ s)) : 2 ∉ s := h

-- @entry set-builder-binder
example : Set ℕ := {x : ℕ | x < 3}

-- @entry Set.ext
#check @Set.ext

-- @entry Set.mem_ofPred_eq
#check @Set.mem_ofPred_eq

-- @entry Even
#check @Even

-- @entry Odd
#check @Odd

-- @entry Nat.even_iff
#check @Nat.even_iff

-- @entry Nat.odd_iff
#check @Nat.odd_iff

-- @entry Iff.symm
#check @Iff.symm

-- @entry inter
example (s t : Set ℕ) : Set ℕ := s ∩ t

-- @entry union
example (s t : Set ℕ) : Set ℕ := s ∪ t

-- @entry sdiff
example (s t : Set ℕ) : Set ℕ := s \ t

-- @entry compl
example (s : Set ℕ) : Set ℕ := sᶜ

-- @entry empty
example : Set ℕ := ∅

-- @entry Set.univ
#check @Set.univ

-- @entry Set.mem_inter_iff
#check @Set.mem_inter_iff

-- @entry Set.mem_union
#check @Set.mem_union

-- @entry Set.mem_compl_iff
#check @Set.mem_compl_iff

-- @entry Set.mem_sdiff
#check @Set.mem_sdiff

-- @entry Set.mem_univ
#check @Set.mem_univ

-- @entry Set.notMem_empty
#check @Set.notMem_empty

-- @entry image
example (f : ℕ → ℕ) (s : Set ℕ) : Set ℕ := f '' s

-- @entry preimage
example (f : ℕ → ℕ) (t : Set ℕ) : Set ℕ := f ⁻¹' t

-- @entry Set.image
#check @Set.image

-- @entry Set.preimage
#check @Set.preimage

-- @entry Set.range
#check @Set.range

-- @entry Function.Injective
#check @Function.Injective

-- @entry Function.Surjective
#check @Function.Surjective

-- @entry Function.Bijective
#check @Function.Bijective

-- @entry Function.LeftInverse
#check @Function.LeftInverse

-- @entry Function.RightInverse
#check @Function.RightInverse

-- @entry Set.mem_image
#check @Set.mem_image

-- @entry Set.mem_preimage
#check @Set.mem_preimage

-- @entry Set.mem_image_of_mem
#check @Set.mem_image_of_mem

-- @entry Set.mem_range
#check @Set.mem_range

-- @entry Set.inter_comm
#check @Set.inter_comm

-- @entry Function.comp_apply
#check @Function.comp_apply

-- @entry mul_eq_zero
#check @mul_eq_zero

-- @entry Classical.choose_spec
#check @Classical.choose_spec

-- @entry Quotient.mk-math
#check @Quotient.mk

-- @entry Quotient.sound-math
#check @Quotient.sound

-- @entry Quotient.exact
#check @Quotient.exact

-- @entry Quotient.lift-math
#check @Quotient.lift

-- @entry Quotient.ind
#check @Quotient.ind

-- @entry Equivalence
#check @Equivalence

-- @entry Equivalence.refl
#check @Equivalence.refl

-- @entry Equivalence.symm
#check @Equivalence.symm

-- @entry Equivalence.trans
#check @Equivalence.trans

-- @entry equiv-rel
example [Setoid ℕ] (a : ℕ) : a ≈ a := Setoid.refl a

-- @entry quot-mk-notation
example [s : Setoid ℕ] (a : ℕ) : Quotient s := ⟦a⟧

-- @entry Nat.Prime
#check @Nat.Prime

-- @entry Nat.minFac
#check @Nat.minFac

-- @entry Nat.dvd_of_mod_eq_zero
#check @Nat.dvd_of_mod_eq_zero

-- @entry Nat.mul_div_cancel'
#check @Nat.mul_div_cancel'

-- @entry Nat.div_add_mod
#check @Nat.div_add_mod

-- @entry Nat.gcdA
#check @Nat.gcdA

-- @entry Nat.gcdB
#check @Nat.gcdB

-- @entry Nat.gcd_eq_gcd_ab
#check @Nat.gcd_eq_gcd_ab

-- @entry Nat.Coprime
#check @Nat.Coprime

-- @entry Nat.minFac_prime
#check @Nat.minFac_prime

-- @entry Nat.minFac_dvd
#check @Nat.minFac_dvd

-- @entry Nat.minFac_le
#check @Nat.minFac_le

-- @entry Nat.dvd_one
#check @Nat.dvd_one

-- @entry Nat.Prime.ne_one
#check @Nat.Prime.ne_one

-- @entry List.prod
#check @List.prod

-- @entry List.dvd_prod
#check @List.dvd_prod

-- @entry List.prod_ne_zero
#check @List.prod_ne_zero

-- @entry Nat.not_prime_zero
#check @Nat.not_prime_zero

-- @entry Nat.pow_mod
#check @Nat.pow_mod

-- @entry ZMod.natCast_eq_natCast_iff'
#check @ZMod.natCast_eq_natCast_iff'

-- @entry nat-modeq-notation
example : 7 ≡ 3 [MOD 4] := rfl

-- @entry Nat.ModEq.add
#check @Nat.ModEq.add

-- @entry Nat.ModEq.mul
#check @Nat.ModEq.mul

-- @entry Nat.ModEq.pow
#check @Nat.ModEq.pow

-- @entry int-modeq-notation
example : (-1 : ℤ) ≡ 3 [ZMOD 4] := rfl

-- @entry Int.ModEq
#check @Int.ModEq

-- @entry ZMod.intCast_zmod_eq_zero_iff_dvd
#check @ZMod.intCast_zmod_eq_zero_iff_dvd

-- @entry Fact
#check @Fact

-- @entry ZMod.pow_card_sub_one_eq_one
#check @ZMod.pow_card_sub_one_eq_one

-- @entry ZMod.pow_card
#check @ZMod.pow_card

-- @entry Nat.ModEq
#check @Nat.ModEq

-- @entry Nat.modEq_and_modEq_iff_modEq_mul
#check @Nat.modEq_and_modEq_iff_modEq_mul

-- @entry pow_succ
#check @pow_succ

-- @entry pow_mul
#check @pow_mul

-- @entry pow_mul'
#check @pow_mul'

-- @entry zero_pow
#check @zero_pow

-- @entry one_pow
#check @one_pow

-- @entry one_mul
#check @one_mul

-- @entry ZMod.natCast_eq_natCast_iff
#check @ZMod.natCast_eq_natCast_iff

-- @entry ZMod.pow_totient
#check @ZMod.pow_totient

-- @entry Nat.totient
#check @Nat.totient

-- @entry insert-literal
example : Finset ℕ := {1, 2, 3}

-- @entry finset-card-notation
open Finset in
example (s : Finset ℕ) : #s = s.card := rfl

-- @entry Finset.range
#check @Finset.range

-- @entry Finset.powerset
#check @Finset.powerset

-- @entry Finset.mem_range
#check @Finset.mem_range

-- @entry Finset.card_range
#check @Finset.card_range

-- @entry Finset.card_le_card
#check @Finset.card_le_card

-- @entry Finset.card_powerset
#check @Finset.card_powerset

-- @entry Set.ncard
#check @Set.ncard

-- @entry Finset.sum
#check @Finset.sum

-- @entry Finset.prod
#check @Finset.prod

-- @entry Finset.sum_range_succ
#check @Finset.sum_range_succ

-- @entry Finset.prod_range_succ
#check @Finset.prod_range_succ

-- @entry Finset.sum_range_zero
#check @Finset.sum_range_zero

-- @entry Finset.sum_range_reflect
#check @Finset.sum_range_reflect

-- @entry Finset.sum_range_sub
#check @Finset.sum_range_sub

-- @entry Finset.prod_range_add_one_eq_factorial
#check @Finset.prod_range_add_one_eq_factorial

-- @entry Nat.factorial
#check @Nat.factorial

-- @entry Finset.exists_ne_map_eq_of_card_lt_of_maps_to
#check @Finset.exists_ne_map_eq_of_card_lt_of_maps_to

-- @entry Finset.card_le_card_of_injOn
#check @Finset.card_le_card_of_injOn

-- @entry Set.MapsTo
#check @Set.MapsTo

-- @entry Set.InjOn
#check @Set.InjOn

-- @entry Finset.mem_coe
#check @Finset.mem_coe

-- @entry Finset.coe_range
#check @Finset.coe_range

-- @entry Finset.sum_comm
#check @Finset.sum_comm

-- @entry Finset.card_eq_sum_ones
#check @Finset.card_eq_sum_ones

-- @entry Finset.sum_const
#check @Finset.sum_const

-- @entry smul_eq_mul
#check @smul_eq_mul

-- @entry Finset.univ
#check @Finset.univ

-- @entry Finset.card_univ
#check @Finset.card_univ

-- @entry Fintype.card
#check @Fintype.card

-- @entry SimpleGraph
#check @SimpleGraph

-- @entry SimpleGraph.degree
#check @SimpleGraph.degree

-- @entry SimpleGraph.edgeFinset
#check @SimpleGraph.edgeFinset

-- @entry SimpleGraph.sum_degrees_eq_twice_card_edges
#check @SimpleGraph.sum_degrees_eq_twice_card_edges

-- @entry Nat.choose
#check @Nat.choose

-- @entry Nat.choose_succ_succ'
#check @Nat.choose_succ_succ'

-- @entry Nat.choose_zero_right
#check @Nat.choose_zero_right

-- @entry Nat.choose_self
#check @Nat.choose_self

-- @entry Nat.choose_one_right
#check @Nat.choose_one_right

-- @entry Nat.choose_symm
#check @Nat.choose_symm

-- @entry Nat.sum_Icc_choose
#check @Nat.sum_Icc_choose

-- @entry abs-notation
example (x : ℝ) : |x| = abs x := rfl

-- @entry abs
#check @abs

-- @entry exists_nat_gt
#check @exists_nat_gt

-- @entry abs_of_pos
#check @abs_of_pos

-- @entry sub_zero
#check @sub_zero

-- @entry one_div_lt
#check @one_div_lt

-- @entry div_lt_iff₀
#check @div_lt_iff₀

-- @entry abs_sub_lt_iff
#check @abs_sub_lt_iff

-- @entry lt_irrefl
#check @lt_irrefl

-- @entry max-math
#check @Max.max

-- @entry le_max_left
#check @le_max_left

-- @entry le_max_right
#check @le_max_right

-- @entry half_pos
#check @half_pos

-- @entry add_halves
#check @add_halves

-- @entry abs_add_le
#check @abs_add_le

-- @entry abs_le
#check @abs_le

-- @entry sub_self
#check @sub_self

-- @entry abs_zero
#check @abs_zero

-- @entry abs_mul
#check @abs_mul

-- @entry div_pos
#check @div_pos

-- @entry abs_pos
#check @abs_pos

-- @entry abs_sub_le
#check @abs_sub_le

-- @entry abs_sub_comm
#check @abs_sub_comm

-- @entry abs_sub_abs_le_abs_sub
#check @abs_sub_abs_le_abs_sub

-- @entry abs_nonneg
#check @abs_nonneg

-- @entry Metric.tendsto_atTop
#check @Metric.tendsto_atTop

-- @entry Real.dist_eq
#check @Real.dist_eq

-- @entry Metric.tendsto_nhds
#check @Metric.tendsto_nhds

-- @entry Filter.eventually_atTop
#check @Filter.eventually_atTop

-- @entry tendsto_nhds_unique
#check @tendsto_nhds_unique

-- @entry Filter.Tendsto.add
#check @Filter.Tendsto.add

-- @entry tendsto_one_div_add_atTop_nhds_zero_nat
#check @tendsto_one_div_add_atTop_nhds_zero_nat

-- @entry tendsto_const_nhds
#check @tendsto_const_nhds

-- @entry abs_sub
#check @abs_sub

-- @entry Filter.Tendsto.div
#check @Filter.Tendsto.div

-- @entry tendsto_of_tendsto_of_tendsto_of_le_of_le
#check @tendsto_of_tendsto_of_tendsto_of_le_of_le

-- @entry Filter.Tendsto.neg
#check @Filter.Tendsto.neg

-- @entry add_zero
#check @add_zero

-- @entry neg_zero
#check @neg_zero

-- @entry neg_div
#check @neg_div

-- @entry funext
#check @funext

-- @entry min-math
#check @Min.min

-- @entry div_le_one
#check @div_le_one

-- @entry irrational_sqrt_two
#check @irrational_sqrt_two

-- @entry Continuous
#check @Continuous

-- @entry ContinuousOn
#check @ContinuousOn

-- @entry ContinuousAt
#check @ContinuousAt

-- @entry UniformContinuous
#check @UniformContinuous

-- @entry Set.Icc
#check @Set.Icc

-- @entry Monotone
#check @Monotone

-- @entry BddAbove
#check @BddAbove

-- @entry intermediate_value_Icc
#check @intermediate_value_Icc

-- @entry tendsto_atTop_ciSup
#check @tendsto_atTop_ciSup

-- @entry Continuous.continuousOn
#check @Continuous.continuousOn

-- @entry continuous_id
#check @continuous_id

-- @entry Continuous.mul
#check @Continuous.mul

-- @entry Metric.continuousAt_iff
#check @Metric.continuousAt_iff

-- @entry Metric.uniformContinuous_iff
#check @Metric.uniformContinuous_iff

-- @entry le_ciSup
#check @le_ciSup

-- @entry ciSup_le
#check @ciSup_le

-- @entry lt_of_lt_of_le
#check @lt_of_lt_of_le

-- @entry min_le_left
#check @min_le_left

-- @entry min_le_right
#check @min_le_right

-- @entry abs_lt
#check @abs_lt

-- @entry one_pos
#check @one_pos

-- @entry add_sub_cancel_left
#check @add_sub_cancel_left

-- @entry sub_sub_cancel_left
#check @sub_sub_cancel_left

-- @entry abs_neg
#check @abs_neg

-- @entry continuous_const
#check @continuous_const

-- @entry Continuous.sub
#check @Continuous.sub

-- @entry Set.mem_Icc
#check @Set.mem_Icc

-- @entry upperBounds
#check @upperBounds

-- @entry IsLUB
#check @IsLUB

-- @entry isLUB_ciSup
#check @isLUB_ciSup

-- @entry inv
example (G : Type*) [Group G] (a : G) : G := a⁻¹

-- @entry extends
class HasTwo (α : Type) extends Zero α, One α

-- @entry CommGroup
#check @CommGroup

-- @entry Monoid
#check @Monoid

-- @entry mul_inv_rev
#check @mul_inv_rev

-- @entry inv_inv
#check @inv_inv

-- @entry monoid-hom
example (G H : Type*) [Group G] [Group H] : Type _ := G →* H

-- @entry MonoidHom
#check @MonoidHom

-- @entry MonoidHom.map_mul
#check @MonoidHom.map_mul

-- @entry MonoidHom.mem_ker
#check @MonoidHom.mem_ker

-- @entry MonoidHom.ker_eq_bot_iff
#check @MonoidHom.ker_eq_bot_iff

-- @entry injective_iff_map_eq_one
#check @injective_iff_map_eq_one

-- @entry units
example : Type := (ZMod 10)ˣ

-- @entry Subgroup
#check @Subgroup

-- @entry Nat.card
#check @Nat.card

-- @entry Subgroup.card_subgroup_dvd_card
#check @Subgroup.card_subgroup_dvd_card

-- @entry Subgroup.card_mul_index
#check @Subgroup.card_mul_index

-- @entry pow_card_eq_one
#check @pow_card_eq_one

-- @entry ZMod.card_units
#check @ZMod.card_units

-- @entry top
example (G : Type*) [Group G] : Subgroup G := ⊤

-- @entry bot
example (G : Type*) [Group G] : Subgroup G := ⊥

-- @entry IsCyclic
#check @IsCyclic

-- @entry Subgroup.zpowers
#check @Subgroup.zpowers

-- @entry Subgroup.eq_top_of_card_eq
#check @Subgroup.eq_top_of_card_eq

-- @entry Subgroup.eq_bot_of_card_eq
#check @Subgroup.eq_bot_of_card_eq

-- @entry Subgroup.zpowers_eq_bot
#check @Subgroup.zpowers_eq_bot

-- @entry Subgroup.mem_zpowers_iff
#check @Subgroup.mem_zpowers_iff

-- @entry Nat.Prime.eq_one_or_self_of_dvd
#check @Nat.Prime.eq_one_or_self_of_dvd

-- @entry Nat.finite_of_card_ne_zero
#check @Nat.finite_of_card_ne_zero

-- @entry abs_of_nonneg
#check @abs_of_nonneg

-- @entry div_le_iff₀
#check @div_le_iff₀

-- @entry Nat.mod_eq_zero_of_dvd
#check @Nat.mod_eq_zero_of_dvd

-- @entry dist
#check @Dist.dist

-- Chapter 46 rows (integrator, 2026-12-09)

-- @entry linear-map
example : Type := (Fin 2 → ℚ) →ₗ[ℚ] ℚ

-- @entry vec-notation
example : Fin 3 → ℚ := ![1, 0, 1]

-- @entry coe-sort
example (f : (Fin 2 → ℚ) →ₗ[ℚ] ℚ) : Type := ↥(LinearMap.ker f)

-- @entry LinearMap
#check @LinearMap

-- @entry Module
#check @Module

-- @entry Module.finrank
#check @Module.finrank

-- @entry FiniteDimensional
#check @FiniteDimensional

-- @entry Submodule
#check @Submodule

-- @entry LinearMap.ker
#check @LinearMap.ker

-- @entry LinearMap.range
#check @LinearMap.range

-- @entry LinearMap.mem_ker
#check @LinearMap.mem_ker

-- @entry LinearMap.mem_range
#check @LinearMap.mem_range

-- @entry LinearMap.map_add
#check @LinearMap.map_add

-- @entry LinearMap.map_smul
#check @LinearMap.map_smul

-- @entry LinearMap.ker_eq_bot
#check @LinearMap.ker_eq_bot

-- @entry LinearMap.range_eq_top
#check @LinearMap.range_eq_top

-- @entry LinearMap.finrank_range_add_finrank_ker
#check @LinearMap.finrank_range_add_finrank_ker

-- @entry Module.finrank_fin_fun
#check @Module.finrank_fin_fun

-- @entry Module.finrank_self
#check @Module.finrank_self

-- @entry Submodule.finrank_le
#check @Submodule.finrank_le

-- @entry finrank_top
#check @finrank_top

-- @entry finrank_bot
#check @finrank_bot

-- @entry cmd-lint
#lint only simpNF in Nat

-- @entry cmd-alias
alias demo_add_comm := Nat.add_comm

end ConstructsMath
