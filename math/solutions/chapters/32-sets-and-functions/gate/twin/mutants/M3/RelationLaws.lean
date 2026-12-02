-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Data.Set.Image
import Mathlib.Tactic.Common
import Mathlib.Tactic.Ring
/-!
# RelationLaws
Gate 32 twin: the five laws of the gate, restated for relations. A relation `r : α → β → Prop`
may relate an input to no output or to many, so a map is the special case that relates each input
to exactly one output. The file defines composition, image and preimage for relations by hand,
without Mathlib's own relation library. One law changes on the way: the image of `s` cut down by a
preimage only contains the image of `s` cut down to `t`. Last, you define "a multiple of 4 apart"
from prose, and the theorems below it test your definition.
-/
namespace RelationLaws

/-- `r` relates each output to at most one input: if `r a₁ b` and `r a₂ b`, then `a₁ = a₂`. -/
def OneToOne {α β : Type*} (r : α → β → Prop) : Prop :=
  ∀ a₁ a₂ b, r a₁ b → r a₂ b → a₁ = a₂

/-- The composite of `r` and `s`: `a` is related to `c` when some `b` has `r a b` and `s b c`. -/
def relComp {α β γ : Type*} (r : α → β → Prop) (s : β → γ → Prop) : α → γ → Prop :=
  fun a c => ∃ b, r a b ∧ s b c

/-- The image of `s` under `r`: every output that `r` relates to some input in `s`. -/
def relImage {α β : Type*} (r : α → β → Prop) (s : Set α) : Set β :=
  {b | ∃ a, a ∈ s ∧ r a b}

/-- The preimage of `t` under `r`: every input that `r` relates to some output in `t`. -/
def relPreimage {α β : Type*} (r : α → β → Prop) (t : Set β) : Set α :=
  {a | ∃ b, b ∈ t ∧ r a b}

/-- Two integers are a multiple of 4 apart when their difference is 4 times some integer. -/
-- >>> GAP s1 (gate): define "a and b are a multiple of 4 apart" for two integers.
def FourApart (a b : Int) : Prop :=
  ∃ k, a - b = 4 * k
-- <<< GAP s1

-- >>> GAP helpers (gate): optional lemmas of your own; you may leave this region empty.
-- <<< GAP helpers

/-! ## Five laws about relations -/

/-- Law 1. Composing two one-to-one relations gives a one-to-one relation. -/
theorem comp_oneToOne {α β γ : Type*} (r : α → β → Prop) (s : β → γ → Prop) (hr : OneToOne r)
    (hs : OneToOne s) : OneToOne (relComp r s) := by
  -- >>> GAP g1 (gate): two inputs related to the same output by the composite are equal.
  unfold OneToOne relComp
  rintro a₁ a₂ c ⟨b₁, h1, h1'⟩ ⟨b₂, h2, h2'⟩
  have hb : b₁ = b₂ := hs b₁ b₂ c h1' h2'
  rw [hb] at h1
  exact hr a₁ a₂ b₂ h1 h2
  -- <<< GAP g1

/-- Law 2. The image of a union under a relation is the union of the images. -/
theorem relImage_union {α β : Type*} (r : α → β → Prop) (s t : Set α) :
    relImage r (s ∪ t) = relImage r s ∪ relImage r t := by
  -- >>> GAP g2 (gate): the two sets have the same elements.
  ext b
  constructor
  · rintro ⟨a, ha | ha, hr⟩
    · exact Or.inl ⟨a, ha, hr⟩
    · exact Or.inr ⟨a, ha, hr⟩
  · rintro (⟨a, ha, hr⟩ | ⟨a, ha, hr⟩)
    · exact ⟨a, Or.inl ha, hr⟩
    · exact ⟨a, Or.inr ha, hr⟩
  -- <<< GAP g2

/-- Law 3. The image of `s` cut down to `t` lies inside the image of `s` cut down by the preimage
of `t`. -/
theorem relImage_inter_sub {α β : Type*} (r : α → β → Prop) (s : Set α) (t : Set β) :
    relImage r s ∩ t ⊆ relImage r (s ∩ relPreimage r t) := by
  -- >>> GAP g3 (gate): every element of the left side is in the right side.
  rintro b ⟨⟨a, ha, hr⟩, hb⟩
  exact ⟨a, ⟨ha, ⟨b, hb, hr⟩⟩, hr⟩
  -- <<< GAP g3

/-- Law 4. No relation on `α` has, among its rows, every predicate on `α`. -/
theorem cantor_rel {α : Type*} (r : α → α → Prop) : ¬ ∀ p : α → Prop, ∃ a, ∀ x, r a x ↔ p x := by
  -- >>> GAP g4 (gate): find a predicate that no row of r matches.
  intro h
  obtain ⟨a, ha⟩ := h (fun x => ¬ r x x)
  have h1 : r a a ↔ ¬ r a a := ha a
  have hn : ¬ r a a := fun hr => h1.mp hr hr
  exact hn (h1.mpr hn)
  -- <<< GAP g4

/-- Law 5. If `g` relates back every pair that `r` relates, and every output is reached by `r`,
then every output goes back through `g` to an input that `r` sends to it. -/
theorem back_of_onto {α β : Type*} (r : α → β → Prop) (g : β → α → Prop)
    (h : ∀ a b, r a b → g b a) (hr : ∀ b, ∃ a, r a b) (ht : ∀ a, ∃ b, r a b) :
    ∀ b, ∃ a, g b a ∧ r a b := by
  -- >>> GAP g5 (gate): for each output, find the input and check both facts.
  intro b
  obtain ⟨a, ha⟩ := hr b
  exact ⟨a, h a b ha, ha⟩
  -- <<< GAP g5

/-! ## Your relation, tested -/

/-- 1 and 9 are a multiple of 4 apart. -/
theorem holds_ref : FourApart 1 9 := by
  -- >>> GAP g6 (gate): 1 and 9 are a multiple of 4 apart.
  exact ⟨-2, by omega⟩
  -- <<< GAP g6

/-- -3 and 1 are, across 0. -/
theorem holds_neg : FourApart (-3) 1 := by
  -- >>> GAP g7 (gate): -3 and 1 are a multiple of 4 apart.
  exact ⟨-1, by omega⟩
  -- <<< GAP g7

/-- 4 and 7 are not, although both are between 4 and 8. -/
theorem kills_m1 : ¬ FourApart 4 7 := by
  -- >>> GAP g8 (gate): 4 and 7 are not a multiple of 4 apart.
  rintro ⟨k, hk⟩
  omega
  -- <<< GAP g8

/-- 1 and 3 are not, although they add up to 4. -/
theorem kills_m2 : ¬ FourApart 1 3 := by
  -- >>> GAP g9 (gate): 1 and 3 are not a multiple of 4 apart.
  rintro ⟨k, hk⟩
  omega
  -- <<< GAP g9

/-- 2 and 4 are not, although both are even. -/
theorem kills_m3 : ¬ FourApart 2 4 := by
  -- >>> GAP g10 (gate): 2 and 4 are not a multiple of 4 apart.
  rintro ⟨k, hk⟩
  omega
  -- <<< GAP g10

/-- Every integer is a multiple of 4 apart from the integer 4 above it. -/
theorem holds_family (n : ℤ) : FourApart n (n + 4) := by
  -- >>> GAP g11 (gate): n and n + 4 are a multiple of 4 apart.
  exact ⟨-1, by omega⟩
  -- <<< GAP g11

/-- No integer is a multiple of 4 apart from the integer 2 above it. -/
theorem kills_family (n : ℤ) : ¬ FourApart n (n + 2) := by
  -- >>> GAP g12 (gate): n and n + 2 are not a multiple of 4 apart.
  rintro ⟨k, hk⟩
  omega
  -- <<< GAP g12

/-- Being a multiple of 4 apart is an equivalence relation: reflexive, symmetric and transitive. -/
theorem equiv : Equivalence FourApart := by
  -- >>> GAP g13 (gate): prove the three properties.
  constructor
  · intro x
    exact ⟨0, by omega⟩
  · rintro x y ⟨k, hk⟩
    exact ⟨-k, by omega⟩
  · rintro x y z ⟨k, hk⟩ ⟨m, hm⟩
    exact ⟨k + m, by omega⟩
  -- <<< GAP g13

/-- No integer is a multiple of 4 apart from the next integer. -/
theorem kills_family2 (n : ℤ) : ¬ FourApart n (n + 1) := by
  -- >>> GAP g14 (gate): n and n + 1 are not a multiple of 4 apart.
  rintro ⟨k, hk⟩
  omega
  -- <<< GAP g14

end RelationLaws
