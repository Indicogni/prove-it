-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ShippingLabels
Rep 02: `rcases` patterns. A parcel's label says how it travels. Each hypothesis below is a
nested `∧`, `∨` or `∃`; take each one apart with one `rcases` and a pattern that names every piece.
-/
namespace ShippingLabels

/-- Express parcels and priority parcels are both signed for, so a parcel of either kind is. -/
theorem signed_either_way (express priority signed : Prop)
    (h : (express ∧ signed) ∨ (priority ∧ signed)) : signed := by
  -- >>> GAP g1 (rep): one `rcases` with a pattern for each side of the `∨`.
  rcases h with ⟨_, hs⟩ | ⟨_, hs⟩
  · exact hs
  · exact hs
  -- <<< GAP g1

/-- A parcel of some weight above 30 that is on the van gives a parcel on the van. -/
theorem heavy_parcel (onVan : Nat → Prop) (h : ∃ kg, kg > 30 ∧ onVan kg) : ∃ kg, onVan kg := by
  -- >>> GAP g2 (rep): name the weight and both facts in one pattern.
  rcases h with ⟨kg, _, hv⟩
  exact ⟨kg, hv⟩
  -- <<< GAP g2

/-- A tracked parcel that goes by air or by road is a tracked air parcel or a tracked road parcel. -/
theorem split_service (tracked air road : Prop) (h : tracked ∧ (air ∨ road)) :
    (tracked ∧ air) ∨ (tracked ∧ road) := by
  -- >>> GAP g3 (rep): one pattern that splits the `∧` and the `∨` inside it.
  rcases h with ⟨ht, ha | hr⟩
  · exact Or.inl ⟨ht, ha⟩
  · exact Or.inr ⟨ht, hr⟩
  -- <<< GAP g3

/-- `signed_either_way` applies to an express parcel that is signed for. -/
theorem signed_either_way_witness : True :=
  signed_either_way True False True (Or.inl ⟨trivial, trivial⟩)

/-- `heavy_parcel` applies to a parcel of 40 kg. -/
theorem heavy_parcel_witness : ∃ kg, kg = 40 := heavy_parcel (fun kg => kg = 40) ⟨40, by decide, rfl⟩

/-- `split_service` applies to a tracked air parcel. -/
theorem split_service_witness : (True ∧ True) ∨ (True ∧ False) :=
  split_service True True False ⟨trivial, Or.inl trivial⟩

end ShippingLabels
