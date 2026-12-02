-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# SubsetIncidences
Count the pairs (element, subset) with the element inside the subset, for the subsets of
`Finset.range 4`, in two ways: subset by subset, adding up sizes, and element by element, counting
the subsets that contain it. Before you run them, predict both numbers. Do they have to agree?
-/
namespace SubsetIncidences

/-- info: 32 -/
#guard_msgs in
#eval ∑ A ∈ (Finset.range 4).powerset, A.card

/-- info: 32 -/
#guard_msgs in
#eval ∑ x ∈ Finset.range 4, ((Finset.range 4).powerset.filter (fun A => x ∈ A)).card

/-- info: 8 -/
#guard_msgs in
#eval ((Finset.range 4).powerset.filter (fun A => 0 ∈ A)).card

-- The same evaluations once more, with anchors, for the lesson's predictions.
#eval ∑ A ∈ (Finset.range 4).powerset, A.card -- @at bySubsets
#eval ∑ x ∈ Finset.range 4, ((Finset.range 4).powerset.filter (fun A => x ∈ A)).card -- @at byElements
#eval ((Finset.range 4).powerset.filter (fun A => 0 ∈ A)).card -- @at containingZero

end SubsetIncidences
